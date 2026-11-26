# Practice 15 — Interview Day

This practice prepares a GitHub portfolio and rehearses a junior Flutter interview. The three warm-ups below are standalone Flutter projects. The portfolio materials use the Users app from Practice 14 as the project reference.

## Run the warm-ups

Use Flutter with Dart 3.7 or newer. From this folder, open one of the projects:

| Folder | What to demonstrate |
|---|---|
| `warmups/shared_counter` | Increment the counter, open the second screen, increment again, then go back and check the same value. |
| `warmups/repository_states` | The initial load shows data. Choose **Fail once**, then **Retry**, then **Load empty** to exercise all four UI states. |
| `warmups/validated_form` | Submit an empty form to see the errors, then enter a name and a valid email. |

Run inside the selected folder:

```powershell
flutter pub get
flutter run -d chrome
```

In `warmups/validated_form`, run `flutter test` to check the email validator.

## Interview materials

- [INTERVIEW.md](INTERVIEW.md) has twenty answers, code references, and three rehearsal stories.
- [NOTES.md](NOTES.md) records the portfolio status and provides fields for observations, feedback, and timed attempts.
- [Practice 14 README draft](practice14/README.md) describes the Users app and includes screenshots of its list and connection error. Complete the team and release details before copying the contents of `practice14/` into the Users project repository.
- [One-page CV](docs/cv.pdf) contains personal details and the Users project from Practice 14. Its fields remain editable. [CV details](docs/CV.md) links each skill to the code that demonstrates it.
