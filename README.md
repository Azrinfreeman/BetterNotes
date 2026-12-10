# BetterNotes

**Sticky notes with real document formatting, backed up to your own Google Drive.**

BetterNotes keeps the feel of desktop sticky notes: each note opens in its own small window on Windows. Inside a note you get headings, checklists, colours, font sizes, quotes, code, pictures and drawings. Notes save on your device first and work offline. A backup to your own Google Drive, like WhatsApp's chat backup, is built and on its way to a release.

`Flutter` `Dart` `flutter_quill` `Google Drive API` `OAuth 2.0 (PKCE)` `sembast` `C++ (Win32)` `Inno Setup`

[**▶ Try it in your browser**](https://azrinfreeman.github.io/BetterNotes/demo/) · no account needed, notes stay in your browser

[**⬇️ Download for Windows**](https://github.com/Azrinfreeman/BetterNotes/releases/latest) · Windows 10 or 11, x64

| Library | Formatting |
| --- | --- |
| <img src="video/betternotes-trailer/public/screens/library-colorful.png" alt="BetterNotes library with colourful note cards, tags and a sidebar" width="480"> | <img src="video/betternotes-trailer/public/screens/formatting.png" alt="A note with headings, a checklist and the formatting toolbar" width="480"> |

<sub>Screenshots use sample notes.</sub>

## Why I built it

I used Windows Sticky Notes every day, but it is too simple for anything longer than a reminder. I wanted notes that still feel like quick sticky notes but can be formatted like a proper document. I also wanted my notes backed up online to my Google Drive, the way WhatsApp backs up chats, so a new or broken PC never means losing them. And I want other people to be able to use it too.

- **Sticky Notes only has basic formatting:** bold, italic, underline, strikethrough, bullet lists and pictures. There are no headings, checklists, text colours, font sizes, quotes or code blocks.
- **Notes stored on one PC are easy to lose** when that PC breaks or is replaced. A backup in your own Drive lets you bring them back on another device.
- **Notes should not need the internet.** Everything saves on the device first, and backup is an extra.
- **Your notes stay in your own account.** Backups go to your Google Drive, not to a server I run.

## Features

| Area | What it does |
| --- | --- |
| Sticky-note windows (Windows) | Each note opens in its own movable, resizable window that can stay on top and reopens where you left it |
| Rich formatting | Headings, checklists, numbered and bullet lists, quotes, code, text and highlight colours, font sizes, links, find in note, undo and redo |
| Pictures and drawing | Paste screenshots, place images inline and draw with a mouse, touch or a pen; pictures are compressed automatically |
| Organise | Titles, tags, favourites, Archive, Trash with undo, saved searches, templates and bulk actions |
| Reminders (Windows) | Notifications with Snooze, even when the app is closed (optional scheduled task) |
| Google Drive backup (requires a configured build) | Backs up to a hidden app folder in your own Drive, checks every upload, keeps the 3 newest backups per device and can back up once a day |
| Backup and export | Complete ZIP backup and restore, version history for each note, Markdown and PDF export |
| Move from Sticky Notes | One-click import of text, formatting, colours, dates and pictures from Windows Sticky Notes |
| Live sync (optional, in development) | Google sign-in with sync through Supabase, which needs your own Supabase project |
| Accessibility | Keyboard shortcuts throughout, high contrast, large text and reduced motion |

## Architecture

```mermaid
flowchart LR
    User["Note windows and library"] --> Controller["Notes controller"]
    Controller --> Local[("Local store (sembast)")]
    Controller --> Backup["Backup archive (ZIP)"]
    Backup --> Drive["Google Drive: hidden app folder"]
    Backup --> Folder["File or folder backup"]
    Controller -.->|"optional, in development"| Sync["Supabase sync"]
    Controller --> Native["Windows: C++ clipboard bridge, reminders, windows"]
```

Every edit is saved to the local store first. Backups are built from that store into one archive that holds notes, formatting, pictures, drawings and history. The Google Drive backup signs in through your browser with OAuth 2.0 and PKCE and only asks for access to its own hidden app folder, so it cannot see the rest of your Drive.

## Design decisions and tradeoffs

| Decision | Why | Cost |
| --- | --- | --- |
| Save on the device first | Notes work offline and typing is never lost to a network error | Backup and sync are separate steps with their own setup |
| Back up to the user's own Google Drive | No server for me to run or pay for, and notes stay in the user's account | A backup is a snapshot, not live sync between devices |
| Only the hidden app folder (`drive.appdata` scope) | The app cannot read or change any of the user's other Drive files | Backups cannot be browsed in the Drive website |
| Check every upload, keep the 3 newest per device | A broken upload never replaces a good backup, and Drive does not fill up | Older backups are deleted |
| Restoring adds copies instead of replacing notes | A restore can never wipe what is on the device now | Restoring twice can create duplicates |
| Daily backup keeps its sign-in in secure storage | Backups can run without signing in each time | Nothing runs while the app is closed |
| A separate window for each note on Windows | It feels like real sticky notes | Startup has to restore many windows reliably |

## Testing and current status

- **186 automated tests passed, 1 skipped**, and `flutter analyze` passed on 11 December 2026. The Google Drive tests use a mock service. The skipped test requires Windows Task Scheduler and runs only when enabled.
- **1.1.5** fixes note windows that could turn grey and block Quit, along with issues in shortcuts, reminders, drawings and backups. The public installer supports offline notes and local backups. Google Drive and Supabase need a configured build.
- **Not yet verified:** Google Drive backup with a real Google account (the Google Cloud project is not set up yet), the unattended daily backup, Android on a real phone, and Supabase sync with a live project.
- The installer is not code-signed, so SmartScreen will warn.

## Roadmap

- [ ] Set up the Google Cloud project and test Drive backup with a real account
- [ ] Release a build with Google Drive sign-in configured
- [ ] Pass Google's app review so anyone can sign in (until then, up to 100 invited test users)
- [ ] Test the Android build on a real phone

## Get started

**Try it:** open the [browser demo](https://azrinfreeman.github.io/BetterNotes/demo/). Notes stay in your browser's storage.

**Use it on Windows:** download the installer from [Releases](https://github.com/Azrinfreeman/BetterNotes/releases/latest) and run it. If SmartScreen warns, choose **More info**, then **Run anyway**.

The [user guide](docs/USER_GUIDE.md) covers every feature, keyboard shortcuts, backups and sync setup.

**Build from source:** install the [Flutter SDK](https://docs.flutter.dev/get-started/install). For Windows, install Visual Studio with **Desktop development with C++** and **C++ ATL** for its x64/x86 build tools. Turn on Developer Mode and run the following commands.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

Without any settings the app runs fully offline. Google Drive backup needs your own Google OAuth client, and Supabase sync needs your own Supabase project. Both are explained in the [cloud backup notes](docs/notes/CLOUD_BACKUP_IMPLEMENTATION.md) and the [user guide](docs/USER_GUIDE.md#connect-google-account-sync).

## Source map

| Folder | What is inside |
| --- | --- |
| `lib/data/` | Note model, local store, backup archive, Google Drive backup, Supabase sync and export |
| `lib/state/` | Notes controller and editor state |
| `lib/desktop/` | Windows integration: note windows, tray, reminders and start-up |
| `lib/ui/` | Library, editor, settings and dialogs |
| `windows/runner/` | Native C++ code for the clipboard and window handling |
| `supabase/` | Database tables and row-level security rules for sync |
| `test/` | Unit, widget and golden tests |
| `docs/` | User guide, privacy policy, tutorials and the website |
| `docs/notes/` | Cloud backup plan and UI design notes |

Development history is in [STATUS.md](STATUS.md).

## License

[MIT](LICENSE).
