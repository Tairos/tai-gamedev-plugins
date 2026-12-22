# Solid by default

The choices that keep a feature working when things overlap, get interrupted or happen twice. Whoever writes the code
follows them, and the checker checks them first. Each rule comes from a real bug; new ones arrive through `/tai-unity:learn`.

When two approaches both work, choose the one with fewer moving parts, and say why in a one-line comment.

## Lifetimes and async

1. **Every async flow is tied to its owner's lifetime.** A service passes the token of a `CancellationTokenSource` it
   cancels and disposes in `Dispose()`; a MonoBehaviour passes `destroyCancellationToken`. No fire-and-forget without one.
   *(Jam 2026: a Map never loaded because a fire-and-forget wait outlived the screen that started it.)*
2. **Every wait on something outside your control has a timeout** and logs an error when it gives up. Never wait
   forever, never fail silently.
3. **After every `await`, check again** that the owner and the objects you're about to touch still exist, and that the
   state is still the one you expect.
4. **Subscribe and unsubscribe in pairs:** a service when it starts and when it's disposed, a view in
   `OnEnable`/`OnDisable`. Keep event bus subscriptions and dispose them.

## State

5. **Something with phases has one state enum**, not several booleans (idle, lifting, stunned, dashing). Each action
   checks the state before it starts.
6. **Every action is safe to trigger twice, and while another one runs.** Decide what wins (ignore, queue, or cancel
   the other) and write it in the plan's "What can go wrong".
7. **Interrupting an action leaves things clean.** A stun, despawn, round reset or Retry releases what the action held
   and restores what it changed.
8. **Animations and feedbacks start from a rest value stored once** (scale, position, rotation), never from whatever
   value they find. Overlapping plays never stack. *(Jam 2026: a Dash during a Grab left the Elf a little more
   stretched each time.)*

## Time and frames

9. **The same result at 30 and 144 fps.** Movement and timers use `Time.deltaTime` or the fixed step. Check at a low
   frame rate when it matters; browser builds run slower.
10. **A press is never lost or used twice.** A button read in `Update` and used in `FixedUpdate` is buffered.

## Objects and scenes

11. **Anything spawned can be despawned at any moment.** Its owner and its listeners cope: tokens disposed, objects
    checked after awaits.
12. **One owner per object.** The owner creates it and destroys it; nothing else destroys it.
13. **One of something that must be unique** (music player, camera rig) is created by the scope that owns it, never by
    whatever needs it.
14. **No mutable statics.** With domain reload off (Enter Play Mode Options), statics keep their values between Play
    sessions. If one is unavoidable, reset it in a
    `[RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]` method.
15. **No runtime lookups by name or type** (`GameObject.Find`, `FindObjectOfType`). References come from the Inspector
    or from injection.

## Failure

16. **Unexpected state logs an error** that says what was expected and where (`Debug.LogError($"[Feature] …", this)`),
    instead of quietly returning.
17. **No silent fallbacks.** A missing reference or config is an error at start, caught by the Inspector validation in
    `Docs/STACK.md` or a check in the installer, not a null that breaks later.

## How the checker reports

One finding per broken rule:
`file:line — Solid N — what breaks, as one concrete scenario — the fix`.
