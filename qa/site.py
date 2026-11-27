#!/usr/bin/env python3
"""Check the one-screen page and, optionally, download the deployed DMG."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright

base = sys.argv[1]
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
with sync_playwright() as browser:
    chromium = browser.chromium.launch(headless=True)
    for label, size in [('desktop', (1440, 970)), ('mobile', (390, 844)), ('narrow', (320, 800))]:
        page = chromium.new_page(viewport={'width': size[0], 'height': size[1]}, accept_downloads=True)
        errors, bad = [], []
        page.on('pageerror', lambda error: errors.append(str(error)))
        page.on('response', lambda response: bad.append(response.url) if response.status >= 400 else None)
        assert page.goto(base).ok
        assert page.locator('h1').inner_text() == 'Nois for Mac.'
        assert page.locator('hr').count() == 1 and page.locator('script, nav, button, footer').count() == 0
        assert page.locator('.thoughts p').count() == 6
        assert page.locator('tbody tr').count() == 4
        assert page.get_by_role('link', name='Source and raw results on GitHub').get_attribute('href') == 'https://github.com/bswiderski-code/nois'
        assert page.evaluate('document.documentElement.scrollWidth === window.innerWidth'), label
        assert page.evaluate("document.querySelector('.icon').naturalWidth > 0")
        assert page.evaluate("getComputedStyle(document.body).backgroundColor === 'rgb(11, 11, 11)'")
        link = page.get_by_role('link', name='Download for Mac')
        assert link.get_attribute('href') in ('Nois.dmg', 'https://github.com/bswiderski-code/nois/releases/download/v2.0.0-preview.1/Nois.dmg')
        page.keyboard.press('Tab')
        assert link.evaluate("a => a === document.activeElement && getComputedStyle(a).outlineStyle === 'solid'")
        page.keyboard.press('Tab')
        read_more = page.get_by_role('link', name='Read more')
        assert read_more.evaluate('a => a === document.activeElement')
        page.keyboard.press('Enter')
        assert page.evaluate('location.hash') == '#why'
        assert page.locator('#why').evaluate('target => target.getBoundingClientRect().top < innerHeight')
        page.evaluate('window.scrollTo(0,0)')
        page.screenshot(path=out / f'{label}.png', full_page=True)
        if label == 'desktop' and '--download' in sys.argv[3:]:
            with page.expect_download() as event:
                link.click()
            assert event.value.suggested_filename == 'Nois.dmg'
            event.value.save_as(out / 'Nois.dmg')
        assert not errors and not bad, (errors, bad)
        print(f'{label}: hierarchy, assets, focus and overflow passed')
        page.close()
