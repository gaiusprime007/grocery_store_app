# My Flutter BLoC Refactor Guide 🧩

A simple step-by-step checklist I follow every time I refactor a feature to use BLoC/Cubit.

I treat this like a recipe. I don't skip steps, even if I think I already know the answer.

---

## 🧠 First, remember what these words mean

Before I start, here's my cheat sheet so I don't get confused mid-task.

- **State** = "What mode is this screen in right now?" Like a traffic light: Red, Yellow, or Green. Only one color is on at a time.
- **Event** = "Something that just happened." Like a doorbell ringing. It doesn't do the work itself — it just announces "this happened!"
- **Cubit** = A simple box that holds the current State. I call a method on it, and it hands back a new State. No event needed.
- **Bloc** = Same as Cubit, but instead of calling a method directly, I send it an Event, and it decides what State to produce. Used when timing matters (like waiting for someone to stop typing).
- **Stream** = A pipe that values flow through over time, instead of getting one value all at once. Like a water tap left running.
- **Repository** = The "messenger." It goes and gets data (from the internet, a database, anywhere) and brings it back. My Cubit/Bloc never fetches data itself — it asks the Repository to do it.

---

## ✅ THE 5 STEPS (do these in order, every single time)

### ☐ Step 1: Write down every "mode" this screen can be in

Before writing any code, I write a plain English list.

**I ask myself:** "What are ALL the different situations this screen could be showing?"

Example for a screen that loads a list of items:
- Still loading
- Loaded successfully (showing the list)
- Something went wrong (showing an error)
- The list is empty (no items found)

**My rule:** At any moment, only ONE of these should be true. If two feel true at the same time (like "loading" AND "has old data showing"), that's okay too — but it means I might need a little flag *inside* one state, not two separate fights.

📝 **My to-do:** Write this list in a comment at the top of my new file before doing anything else.

---

If I emit this, does the user still see the product/list/whatever they were just looking at?" Yes → nest it as a property. No → separate state.

### ☐ Step 2: Decide — Cubit or Bloc?

**I ask ONE question:** "Do multiple different things trigger this, where timing or order matters?"

| If the trigger is... | I use... |
|---|---|
| One button tap → one simple result | **Cubit** |
| Typing in a search box (need to wait for them to stop) | **Bloc** (debounce) |
| Scrolling to load more items | **Bloc** (throttle) |
| A button that could get double-tapped by accident | **Bloc** (droppable) |
| Multiple unrelated things updating the same status (like login from a button, AND a session timing out on its own) | **Bloc** |
| A simple form, a toggle switch, a single fetch-on-page-load | **Cubit** |

📝 **My to-do:** If I'm not sure, I default to **Cubit**. It's simpler, and I can always upgrade to Bloc later if I find I need timing control.

---

### ☐ Step 3: Build my States

I turn my Step 1 list into real classes. One class per mode.

**My rules:**
- [ ] Each state is its own separate class (not one big class with a bunch of `true`/`false` fields)
- [ ] Each state only carries the data IT needs (a Loading state needs nothing, a Loaded state needs the data, an Error state needs a message)
- [ ] I never mutate a state. I always build a brand new one when something changes.
- [ ] I use `sealed class` (or `Equatable`/`freezed`) so Dart can warn me if I forget to handle one of the modes later

📝 **My to-do:** Create a `_state.dart` file. One class per mode from Step 1.

---

### ☐ Step 4: Build my Events (ONLY if I picked Bloc in Step 2)

If I'm using a Cubit, I skip this step completely — Cubit just uses normal methods.

If I'm using Bloc, I name every event like **something that already happened**, not like a command.

✅ Good: `SearchQueryChanged`, `LoadMoreRequested`, `RefreshButtonPressed`
❌ Bad: `FetchData`, `DoSearch`, `UpdateScreen`

📝 **My to-do:** Create an `_event.dart` file. One class per "thing that can happen."

---

### ☐ Step 5: Wire up the architecture (the layers)

I never let layers skip around each other. Data always flows in ONE direction:

```
UI  →  Cubit/Bloc  →  Repository  →  Service (API / Firebase / Database)
```

**My checklist:**
- [ ] My Cubit/Bloc NEVER imports anything related to widgets (`BuildContext`, `Navigator`, `showDialog`) — that stuff belongs in the UI, reacting to state
- [ ] My Cubit/Bloc NEVER calls the API or database directly — it asks the Repository to do it
- [ ] My Repository doesn't know my Cubit/Bloc exists — it just gives data when asked
- [ ] Navigation/dialogs happen in a `BlocListener`, reacting to a state — never inside the Cubit/Bloc itself

📝 **My to-do:** Create (or reuse) a Repository for this feature. The Cubit/Bloc only ever talks to the Repository, nothing lower.

---

## 🛠 My Practical Refactor Checklist (per feature)

When I refactor one existing feature (e.g. one screen) from old code to BLoC, I go down this list in order:

1. [ ] Find the screen/widget I'm refactoring
2. [ ] Step 1: List its modes in plain English (write as a comment)
3. [ ] Step 2: Decide Cubit or Bloc
4. [ ] Step 3: Write the State classes
5. [ ] Step 4: Write the Event classes (Bloc only)
6. [ ] Step 5: Make sure a Repository exists for the data this feature needs
7. [ ] Write the Cubit/Bloc class itself — methods (Cubit) or `on<Event>` handlers (Bloc) that call the Repository and `emit()` results
8. [ ] Wrap the screen with `BlocProvider`
9. [ ] Replace old UI logic with `BlocBuilder` (for rebuilding UI based on state)
10. [ ] Add `BlocListener` ONLY if this screen needs side effects (navigation, snackbars, dialogs)
11. [ ] Delete the old state-management code (GetX controller, setState, etc.) once the new version works
12. [ ] Test: trigger every mode from Step 1 and make sure the UI shows the right thing for each one

---

## 🚫 Mistakes I Watch Out For

- [ ] Did I call `emit()` from outside the Cubit/Bloc? → Not allowed. Only the Cubit/Bloc itself can emit.
- [ ] Did I mutate a list/object instead of making a new one? → This causes the UI to silently NOT rebuild.
- [ ] Did I put `BuildContext` or `Navigator` inside my Cubit/Bloc? → Move it to a `BlocListener` instead.
- [ ] Did I pick Bloc just because it "feels more proper"? → If there's no timing/debounce concern, Cubit is correct and simpler.
- [ ] Did I cram two unrelated state lists into one big Cubit/Bloc? → Split them. (Example: a login form's state and the app's overall "is anyone logged in" status are TWO separate things, not one.)

---

## 🎯 Before I call a feature "done"

- [ ] Every mode from my Step 1 list has a matching State class
- [ ] The UI never decides what to do with `if/else` chains on raw booleans — it switches on the State type
- [ ] No direct API/database calls inside the Cubit/Bloc — only inside the Repository
- [ ] No `Navigator` or `BuildContext` inside the Cubit/Bloc
- [ ] Old state management code for this feature is fully removed