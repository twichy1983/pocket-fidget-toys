# The iPhone and iPad app

An Xcode project that puts the toys in a real app for the App Store. It has its own copy of the web page, so the main `index.html` is never changed by anything here.

What the app does that the web page can't:

- It works with no internet. The 3D engine and the font are inside it.
- iPhones really vibrate. Web pages can't make them do that.
- The globe and the glitter follow the phone's movement without asking first.
- Sharing opens the iPhone's own share sheet. It sends the link to the web page.
- It uses the whole screen, with no browser bars.

It needs iOS 17.5 or later, which is any iPhone from the XS and XR on.

## Putting it on the App Store without a Mac

Xcode only runs on a Mac, so GitHub's Mac computers do that part. Everything below works from Windows.

### 1. Test it for free

On GitHub, open **Actions > iPhone app > Run workflow**, choose **Test it** and run it. It builds the app and opens every toy on a pretend iPhone and iPad. When it finishes, the pictures are at the bottom of the run's page. They are also the pictures the App Store asks for.

### Try it on your own iPhone for free

This doesn't need the $99 membership. It needs an iPhone with iOS 17.5 or later, a cable and an Apple ID. The app works for 7 days, then you install it again.

1. On GitHub, run the workflow with **Make an install file**. When it finishes, download **iPhone install file** from the bottom of the run's page and unzip it to get `FidgetToys.ipa`.
2. On Windows, remove the Microsoft Store versions of iTunes and iCloud if you have them, because Sideloadly doesn't work with those. Then install [iTunes](https://www.apple.com/itunes/download/win64) and [iCloud](https://updates.cdn-apple.com/2020/windows/001-39935-20200911-1A70AA56-F448-11EA-8CC0-99D41950005E/iCloudSetup.exe) from Apple, restart, and install [Sideloadly](https://sideloadly.io). Its site has the same two Apple links, in a box that opens after you press **Windows**.
3. Plug in the iPhone, unlock it and tap **Trust**.
4. Drag `FidgetToys.ipa` into Sideloadly, enter an Apple ID and press **Start**. Sideloadly isn't made by Apple, so a spare Apple ID is safer than your main one.
5. On the iPhone, open **Settings > General > VPN & Device Management**, tap the Apple ID and trust it.
6. Turn on **Settings > Privacy & Security > Developer Mode**. The iPhone restarts. The switch may only show up after step 4.

To keep your scores, install the new copy over the old one with the same Apple ID.

### 2. Join the Apple Developer Program

Sign up at <https://developer.apple.com/programs/enroll/>. It costs 99 US dollars a year, and Apple can take a day or two to approve it.

If you join as yourself and not as a company, the App Store shows **your legal name** as the seller.

### 3. Tell Apple about the app

1. At <https://developer.apple.com/account/resources/identifiers/list>, press **+**, then choose **App IDs > App**. Under Bundle ID choose **Explicit** and enter `io.github.twichy1983.pocketfidgettoys`. This can't be changed after the first upload.
2. At <https://appstoreconnect.apple.com/apps>, press **+ > New App**. Choose iOS and the bundle ID you just made. For SKU, any word will do. If the name is taken, pick another.

### 4. Give GitHub permission to send it

1. In App Store Connect, open **Users and Access > Integrations > App Store Connect API > Team Keys** and make a key with the **Admin** role. Signing without a Mac doesn't work with a lower one.
2. Download the key, a `.p8` file. Apple only lets you download it once. Never put it in this folder: the project is public.
3. On GitHub, open **Settings > Secrets and variables > Actions** and add these four secrets. Only the build can read them.

| Name | What goes in it |
| --- | --- |
| `APPLE_KEY` | Everything inside the `.p8` file (open it in Notepad) |
| `APPLE_KEY_ID` | The Key ID next to the key |
| `APPLE_ISSUER_ID` | The Issuer ID above the list of keys |
| `APPLE_TEAM_ID` | The Team ID at <https://developer.apple.com/account>, under Membership details |

### 5. Send it to Apple and try it on your phone

Run the workflow again and choose **Send to Apple**. After Apple has processed it, the app shows up in App Store Connect under **TestFlight**. Add yourself as an internal tester, get the TestFlight app on your iPhone, and install the toys from there.

### 6. Submit it

Fill in the app's page with the text in [STORE-LISTING.md](STORE-LISTING.md) and the pictures from step 1, pick the build, and press **Add for Review**.

## With a Mac

Open `FidgetToys.xcodeproj` in Xcode 26 or later, choose your team under **Signing & Capabilities**, and press Run. To send it to Apple, choose **Product > Archive**.

## When the web page changes

```
node ios/tools/update-web.js
```

This makes the app's copy again from the main `index.html`, which it only reads. It also swaps brand and school names for plain ones, and stops if one it knows about is left over. To change a name, edit the list in `update-web.js`. Then run **Send to Apple** with a higher version number.

## What is where

| File | What it does |
| --- | --- |
| `FidgetToys/ToysViewController.swift` | Shows the toys and connects them to the phone |
| `FidgetToys/Haptics.swift`, `Motion.swift` | Vibration and the motion sensor |
| `FidgetToys/AppFiles.swift` | Hands the page its files, and keeps a second copy of the player's scores |
| `FidgetToys/Web/index.html` | The app's copy of the web page. Don't edit it: `update-web.js` replaces it |
| `FidgetToys/Web/native.js` | The page's side of the connection |
| `tools/update-web.js`, `tools/globes/` | Makes the app's copy of the page, with its own names and its own pictures of the two school globes |
| `tools/pictures.sh` | Takes the pictures, on GitHub's Mac |
| `privacy.html` | The privacy page the App Store asks for |
| `../.github/workflows/ios.yml` | The build. GitHub only looks for it there, so it can't be in this folder |

[three.js](https://threejs.org) (MIT) and the [Fredoka](https://github.com/hafontia/Fredoka-One) font (SIL Open Font License) are included. Their licenses are in `FidgetToys/Web/licenses`.
