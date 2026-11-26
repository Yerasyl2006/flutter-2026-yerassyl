# Junior Flutter interview

The handout identifies questions 10 and 14. The remaining prompts are a rehearsal set based on the course projects, to be checked against the lecture bank when available. Add ★ next to any answer that starts with “it depends” or takes longer than 40 seconds in rehearsal. Paths under `lib/` and `test/` refer to the Users app in Practice 14 unless the answer specifies a warm-up.

## 1. What is a widget?

A widget is an immutable description of a portion of the UI. In `lib/app.dart`, `App` describes the theme and the root screen. Flutter can update an existing element when the new widget at that location has the same type and key.

## 2. StatefulWidget versus StatelessWidget?

A `StatefulWidget` has a separate `State` object that can retain mutable data across builds. In `lib/features/users/new_user_screen.dart`, the state object owns the form controllers. Flutter may replace the widget configuration while retaining its mounted state.

## 3. What is BuildContext?

A `BuildContext` represents a widget's location in the element tree. In `lib/features/users/users_screen.dart`, that location gives the screen access to both its providers and the navigator. Ancestor lookup starts from that context, so a context above a newly added provider cannot read the provider below it.

## 4. What does setState do?

`setState` runs a synchronous mutation and schedules a rebuild for the associated state. In `warmups/shared_counter/lib/main.dart`, the counter uses `notifyListeners` instead because both routes share its value. A `setState` callback must finish synchronously, so await work before entering that callback.

## 5. What are keys for?

A key helps Flutter match a new widget configuration with an existing element. In `lib/main.dart`, `ValueKey(host)` identifies the signed-in provider subtree. Changing the key replaces that subtree, creating a new API client and state for the new host.

## 6. How does Navigator work?

`Navigator` keeps a stack of routes. In `lib/features/users/users_screen.dart`, the New user button pushes a `MaterialPageRoute`. The future from `push` completes with the value supplied when that route is popped.

## 7. How does Flutter lay out widgets?

A parent sends constraints, the child picks an allowed size, and the parent positions it. In `lib/features/users/users_screen.dart`, `Expanded` gives the users list the remaining height in a `Column`. This gives the scrolling list a bounded viewport while the offline banner can keep its own height.

## 8. How do you validate a form?

A `Form` coordinates its fields, whose validators return an error message or null. In `warmups/validated_form/lib/main.dart`, a `GlobalKey<FormState>` lets the submit handler call `validate` on the existing form. Keeping the validator in `validation.dart` makes the rule testable without building a widget tree.

## 9. What is ChangeNotifier?

A `ChangeNotifier` lets callers register callbacks and informs them with `notifyListeners`. In `lib/features/users/users_model.dart`, the model notifies when a load begins and when it finishes. A load may complete after disposal, so the model guards the final notification with a disposal flag.

## 10. What is the difference between watch, read and select?

`watch` subscribes to provider updates, `read` fetches the current value once, and `select` subscribes to a chosen projection. In `lib/features/users/users_screen.dart`, the list watches the model, while `lib/features/users/new_user_screen.dart` reads it in the save handler and selects `saving` in build. Selecting the boolean lets the save control skip rebuilds for notifications that leave that boolean unchanged.

## 11. Why put a provider above MaterialApp?

Widgets look up providers among their ancestors. In `warmups/shared_counter/lib/main.dart`, the provider above `MaterialApp` gives the navigator and both counter routes access to one counter instance. A provider inside a single route is scoped to that route's subtree, so a second route may require an explicitly shared instance.

## 12. What are a Future and async/await?

A `Future` represents one eventual value or error, and `await` suspends the current async function until it completes. In `lib/features/users/users_model.dart`, `load` awaits the repository before publishing the result. Awaiting I/O lets the event loop continue, while CPU-heavy synchronous work in the same isolate can still stall rendering.

## 13. What makes a REST request fail?

The transport can fail, the server can return an unexpected status, or the body can violate the expected format. In `lib/core/api/api_client.dart`, these cases become typed errors the UI can handle. The client checks status before decoding the body, so an invalid body on a 503 still produces a server error.

## 14. Why can casting JSON int to double fail?

On the Dart VM, decoded JSON numerals can be `int` or `double`, and an `as double` cast checks the current type. In `lib/features/users/geo.dart`, the actual API uses strings for coordinates and the model calls `double.parse`. For a contract that accepts either numeric representation, `(value as num).toDouble()` accepts both and still rejects strings.

## 15. Why introduce a repository interface?

A repository defines how application code reads or writes domain data. In `lib/features/users/user_repository.dart`, `UserRepository` gives `UsersModel` one contract for HTTP and fake implementations. This makes retry and error scenarios reproducible without a network or widget context.

## 16. How should a screen represent loading and errors?

A UI state identifies what the screen can currently display. In `warmups/repository_states/lib/main.dart`, one switch renders loading, error, empty or data from a sealed state. The compiler checks the exhaustiveness of that switch, so a new state requires a UI decision.

## 17. Where should settings, tokens and cached data live?

Choose storage according to the data's sensitivity and lifetime. In `lib/features/settings/settings_model.dart`, preferences store the theme and city, while `lib/core/storage/secure_store.dart` and `lib/features/users/users_cache.dart` handle the demo token and directory cache. The cache includes the API host in its identity so staging cannot read production's list.

## 18. What is the difference between a unit test and a widget test?

A unit test checks a logic unit, while a widget test checks UI behavior in a controlled Flutter widget tree. `test/features/users/user_test.dart` checks data behavior and `test/features/users/users_screen_test.dart` exercises the users UI. A widget test can pump virtual time to drive an asynchronous UI transition predictably.

## 19. When do you check mounted?

After an asynchronous gap, check `mounted` before using a context or state that might have been removed. In `lib/features/users/new_user_screen.dart`, the save handler checks it after waiting before popping the route or showing a snack bar. The model has a separate lifecycle, so it guards its own notifications without using widget context.

## 20. What identifies an Android release?

The app identifier, signing certificate, version and build number are separate pieces of release identity. In `pubspec.yaml`, the Users project sets `1.0.1+2`, which its Android project resolves to the display version and build code for the standalone APK. Android uses the signing identity when deciding whether it can accept an update for the same app identifier.

## Bug story — malformed latitude

Rehearsal draft based on the recorded Practice 13 stack trace and the regression test retained in Practice 14. Replace the first guess with the one you actually made.

1. **Symptom** — A replayed request returned HTTP 200, but the Users list could not be loaded.
2. **First guess to verify** — I would first check whether the HTTP request itself had failed.
3. **What exposed it** — The top application frame in the stack trace pointed to `Geo.fromJson`. The fixture sent a JSON number for latitude where the decoder expected a string.
4. **Fix** — The repository reports a `BadResponseException` with the item path. The screen can then show an unreadable-data message, and `test/features/users/user_repository_test.dart` checks the case.
5. **Habit** — When an HTTP 200 still fails, read the first application frame and replay the smallest payload that reproduces it.

## Design decision — inject the HTTP client

The Users feature needs to cover successful requests, network failures, malformed bodies and status errors. I would explain that `lib/core/api/api_client.dart` takes an `http.Client` in its constructor, so the app can use a real client while `test/features/users/practice12_regression_test.dart` can supply a `MockClient`. Constructing the client inside every request would couple those tests to network behavior or force them to intercept it at a lower level.

## What I would change — build the fake first

In the next version I would define the repository contract and make a fake cover loading, empty, error and success before wiring in the endpoint. That would let me demonstrate and test all four screens early and handle API-specific error mapping in the repository. The second warm-up is a small example of that plan.
