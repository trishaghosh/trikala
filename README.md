# trikalā · Works in clay

[Gallery](https://trishaghosh.github.io/trikala/) · [Photo archive](PHOTOS.md) · [Blue Rim study](https://trishaghosh.github.io/trikala/vessel.html?work=blue-rim) · [Edit the catalogue](works.js)

Trisha’s ceramics gallery and studio journal. The initial Blue Rim drawing is an AI-generated study based on a photograph. Its title, notes and material descriptions are provisional.

## View a copy

```sh
git clone https://github.com/trishaghosh/trikala.git
cd trikala
```

Open **index.html** in a modern browser with JavaScript enabled. All photos, illustrations, lettering and the fish mark are local. No build, server, login or package install is needed. You can also [download the ZIP](https://github.com/trishaghosh/trikala/archive/refs/heads/main.zip), extract it, and open the same file.

## Find existing photos

Start with the [photo archive](PHOTOS.md). Each folder groups views of a piece, set or studio session. To feature an archived work, reuse its folder name as the ID in **works.js**. For example, `rust-bottle` uses `images/rust-bottle/cover.jpg`. To include another view in its journal, set `"photo": "view-02.jpg"` on the entry.

Photos are public on GitHub even when they are absent from the gallery. To archive new images without changing the gallery, add a link for each file in **PHOTOS.md**, for example `[2](images/rust-bottle/view-02.jpg)`. Stage **PHOTOS.md** alongside the new images. The site check accepts images linked from either **works.js** or **PHOTOS.md**.

## Add a work

1. In your clone, run `git pull --ff-only` before editing. If you already have work in progress, save and commit it first.
2. Choose a short, permanent ID such as `lotus-bowl`. Create **images/lotus-bowl/** and add a web-ready **cover.jpg**. Keep originals and private notes outside this public repository. Check that the photo has no location data or private details.
3. Open **works.js**. Insert the following object after the opening `[` and set `takenAt` to the cover photo’s capture date. Keep the comma between this object and the next one. Save the file as UTF-8.

```json
{
  "id": "lotus-bowl",
  "takenAt": "2026-12-20",
  "title": "Lotus Bowl",
  "alt": "A shallow green bowl with a scalloped rim"
}
```

4. Refresh **index.html**. A work without journal entries opens in the photo viewer. Click the colour dots to preview each palette.

## Add a journal or process photos

For the same example, replace the small object above with this one and put **throwing.jpg** next to **cover.jpg**. The example details are fictional. Omit anything you have not recorded.

```json
{
  "id": "lotus-bowl",
  "takenAt": "2026-12-20",
  "title": "Lotus Bowl",
  "alt": "A shallow green bowl with a scalloped rim",
  "study": "Study 02 / 2026",
  "description": "An experiment with a petal-shaped rim.",
  "facts": {
    "Clay": "White stoneware",
    "Glaze": "Celadon",
    "Technique": "Wheel thrown, altered rim",
    "Firing": "Cone 6"
  },
  "journal": [
    {
      "date": "2026-12-10",
      "title": "Throwing",
      "photo": "throwing.jpg",
      "alt": "The damp bowl on the wheel",
      "text": "I left the rim thick enough to push it out into petals."
    },
    {
      "date": "2026-12-20",
      "title": "After firing",
      "photo": "cover.jpg",
      "text": "The glaze pooled under the folds.",
      "next": "Try a thinner rim on the second bowl."
    }
  ]
}
```

**The gallery starts with the newest cover at the top right and runs right to left across each row.** Equal dates keep their file order. Undated works appear last. Use the original photo’s timestamp before importing it, since the web copy omits EXIF metadata.

A non-empty `journal` automatically links the gallery tile to `vessel.html?work=lotus-bowl`. The gallery’s Journal link opens the first work in the file with entries. Other journals are linked below the entries. Journal stages stay in the order you write them. No new HTML page is needed.

### Catalogue reference

Use double quotes, separate objects with commas and leave the last object without a trailing comma. Keep the outer `window.trikala = [ ... ];`. Image names are relative to **images/<work-id>/**. Use lowercase letters, numbers and hyphens. Match capitalisation exactly.

| Field | Purpose |
| --- | --- |
| `id`, `title`, `alt` | Required. Unique folder/URL ID, gallery title and image description. Keep the ID stable when renaming a piece. |
| `takenAt` | Camera-local capture date such as `2026-12-20` or `2026-12-20T14:30:00`. Update this when replacing a cover. |
| `cover` | Defaults to `cover.jpg`. A different filename such as `bowl.png` is allowed. |
| `layout`, `position` | Optional `wide` for a landscape photo, `portrait` for a taller row or `cutout` for a transparent vessel. Optional crop position such as `50% 35%`. |
| `study`, `description`, `facts` | Optional study label, introduction and label/value pairs for the artwork page. |
| `illustration`, `illustrationAlt` | Optional drawing filename and description. The cover appears if no drawing is available. |
| `journal` | Ordered list of entries. Each needs `title` and `text`. Add `date`, `photo`, `alt`, a close-up `detail` image or a `next` reflection if useful. |

## Optional Windows photo import

From the repository folder in PowerShell, this command copies a JPEG's primary still without recompressing it. It omits standard EXIF/GPS, XMP, IPTC and comment headers, extra HDR images and appended motion clips. It leaves the source intact. Choose a different output name for each process photo. Export an upright JPEG first if your camera relies on rotation metadata.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\Import-Photo.ps1 -Source "C:\Photos\lotus.jpg" -Work lotus-bowl
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\Import-Photo.ps1 -Source "C:\Photos\wheel.jpg" -Work lotus-bowl -Name throwing
```

## Check and publish

On Windows, run this check after editing. It checks catalogue structure, duplicate IDs, photo references, unreferenced files and common GPS tags in JPEGs and PNGs. Review WebP metadata separately.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\Check-Site.ps1
```

Preview both the gallery and study locally. To publish the example, run these commands from the repository folder. Substitute your actual work ID.

```sh
git status --short
git add works.js images/lotus-bowl
git diff --cached --stat
git commit -m "Add Lotus Bowl and its studio journal"
git push origin main
```

Only people with write access can push. Others can fork and open a pull request. For an edit with no new photos, stage just `works.js`. When switching computers, clone once, then run `git pull --ff-only` before each new session.

GitHub Pages serves **main → / (root)**. A successful push to main triggers a deployment. Check [Actions](https://github.com/trishaghosh/trikala/actions) for progress. [GitHub Pages setup guide](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site).

### Files

- **works.js** and **images/** hold the public catalogue.
- **index.html** and **vessel.html** provide the gallery and study layouts.
- **gallery.js** renders the catalogue. **ink.js** handles colour themes and the photo viewer.
- **trikala-cobalt.svg** is the default wordmark on warm cream. The palette controls switch to **trikala-madder.svg** or **trikala-olive.svg**. **mark.svg** is the fish in the footer and browser tab. **style.css** controls presentation.
- **tools/** contains the optional Windows helpers.

Everything pushed here is public, including earlier commits. Keep camera rolls, working files and credentials outside Git. Please ask Trisha before reusing photographs, illustrations or branding.
