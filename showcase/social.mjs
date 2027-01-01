// Render the site’s link preview from the same logo, type and turbine as the homepage.
import { chromium } from 'playwright-core'
import { fileURLToPath } from 'node:url'
const site = new URL('../www/', import.meta.url)
const browser = await chromium.launch(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' })
try {
  const page = await browser.newPage({viewport:{width:1200, height:630}})
  await page.goto(new URL('img/', site).href)
  await page.setContent(`<!doctype html><meta charset="utf-8">
    <link rel="stylesheet" href="../site.css">
    <style>
      body{padding:61px 66px;width:1200px;height:630px;overflow:hidden;position:relative}
      .brand{display:flex;align-items:center;font-size:48px;letter-spacing:-.05em}
      h1{font-size:108px;margin-top:78px;line-height:.97}
      span{color:var(--signal)}
      aside{position:absolute;left:550px;top:0;display:grid;place-items:center;width:650px;height:630px;
        background:linear-gradient(#ffffff08 1px,transparent 1px),linear-gradient(90deg,#ffffff08 1px,transparent 1px);
        background-size:44px 44px}
      footer{position:absolute;bottom:64px;font:17px Plex;letter-spacing:.13em;color:var(--muted)}
    </style>
    <div class="brand"><img width="56" src="cobview.svg">CobView</div>
    <h1>3D model<br>viewer<span>.</span></h1><footer>MESHES &nbsp; / &nbsp; SCANS &nbsp; / &nbsp; CAD</footer>
    <aside><img width="600" src="rotor.webp"></aside>`)
  await page.evaluate(async () => {
    await Promise.all(Array.from(document.images, image => image.decode()))
    await document.fonts.ready
  })
  await page.screenshot({ path: fileURLToPath(new URL('img/og.png',site)) })
} finally {
  await browser.close()
}
