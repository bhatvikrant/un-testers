# UnSplit, signed in

Read AGENT_BRIEF.md and follow it, with these changes.

- UnSplit splits shared expenses between friends and groups and says who owes whom. It runs on
  this machine with an empty test database, and you are already signed up as a new user through
  a test-only sign-in. The real app signs in with Google, which you never see: do not report the
  sign-in, nor anything about `localhost`.
- The goal in personas.json was written for a website. Yours is: add two friends (by name, with
  addresses like `friend1@example.com`), make a group with them, add an expense split unequally,
  then find who owes what and settle one debt. After that, try what your persona would
  (another currency, an itemized bill, search, the settings).
- You have no camera and cannot pick a photo, and no e-mail is sent from here: a receipt scan
  that does nothing or an invitation that never arrives is not a finding.
