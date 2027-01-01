import LeaVenTex.Document

/-! Benchmarks for large inputs. Run with `lake exe benchmarks`.
See `docs/benchmarks.md`. -/

open Lean LeaVenTex

/-- Render repetitions per case; the median is reported. -/
def renderRuns : Nat := 5

def manyTheorems : String :=
  String.join ((List.range 2000).map fun i =>
    s!"theorem t{i} (a b : Nat) : a + b + {i} = a + b + {i} := rfl\n")

def longExpressions : String :=
  let sum := String.intercalate " + " (List.replicate 200 "n")
  String.join ((List.range 20).map fun i =>
    s!"theorem t{i} (n : Nat) : {sum} = {sum} := rfl\n")

def manyBinders : String :=
  let binders := String.intercalate " " ((List.range 200).map fun i => s!"x{i}")
  String.join ((List.range 20).map fun i =>
    s!"theorem t{i} ({binders} : Nat) : x0 = x0 := rfl\n")

def cases : List (String × String) :=
  [("many-theorems", manyTheorems),
   ("long-expressions", longExpressions),
   ("many-binders", manyBinders)]

unsafe def runCase (name source : String) : IO UInt32 := do
  initSearchPath (← findSysroot)
  enableInitializersExecution
  let start ← IO.monoMsNow
  let result ← extractFile source s!"{name}.lean"
  let elaborated ← IO.monoMsNow
  unless result.errors.isEmpty do
    for e in result.errors do
      IO.eprintln e
    return 1
  let mut times : Array Nat := #[]
  let mut allocations := 0
  let mut bytes := 0
  for _ in [0:renderRuns] do
    let allocationsBefore ← IO.getNumHeartbeats
    let before ← IO.monoNanosNow
    let doc ← IO.lazyPure fun _ => buildDocument s!"{name}.lean" result.items {} result.env?
    bytes := doc.latex.utf8ByteSize
    let after ← IO.monoNanosNow
    allocations := (← IO.getNumHeartbeats) - allocationsBefore
    times := times.push ((after - before) / 1000000)
  let render := (times.qsort (· < ·))[renderRuns / 2]!
  let perSecond := result.items.size * 1000 / max render 1
  IO.println s!"| {name} | {result.items.size} | {bytes / 1024} | {elaborated - start} | {render} | {perSecond} | {allocations} |"
  return 0

/-- Each case runs in its own process so that one does not affect another. -/
unsafe def main (args : List String) : IO UInt32 := do
  match args with
  | [] =>
    IO.println "| Case | Declarations | Output (KiB) | Elaboration (ms) | Render (ms) | Declarations/s | Small allocations |"
    IO.println "| --- | --- | --- | --- | --- | --- | --- |"
    (← IO.getStdout).flush
    let exe := (← IO.appPath).toString
    let mut failed := false
    for (name, _) in cases do
      let child ← IO.Process.spawn { cmd := exe, args := #[name] }
      if (← child.wait) != 0 then
        failed := true
    return if failed then 1 else 0
  | [name] =>
    match cases.lookup name with
    | some source => runCase name source
    | none =>
      IO.eprintln s!"unknown case '{name}'"
      return 1
  | _ =>
    IO.eprintln "usage: lake exe benchmarks [case]"
    return 1