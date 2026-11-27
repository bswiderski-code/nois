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
        assert page.locator('.argument').count() == 3
        assert page.locator('.comparison figcaption').text_content().endswith('Not a measurement.')
        assert page.get_by_role('link', name='Version 2.1.0 · Release notes').get_attribute('href').endswith('/releases/latest')
        assert 'not notarized' not in page.locator('main').text_content().lower()
        assert page.locator('.signal-trace').evaluate("path => getComputedStyle(path).animationName") == 'draw'
        assert not page.locator('#why').is_visible()
        assert page.evaluate("getComputedStyle(document.documentElement).scrollBehavior === 'smooth'")
        assert page.locator('table, .metrics').count() == 0
        assert 'benchmark' not in page.locator('main').text_content().lower()
        assert page.evaluate('document.documentElement.scrollWidth === window.innerWidth'), label
        assert page.evaluate("document.querySelector('.icon').naturalWidth > 0")
        assert page.evaluate("getComputedStyle(document.body).backgroundColor === 'rgb(11, 11, 11)'")
        link = page.get_by_role('link', name='Download for Mac')
        assert link.get_attribute('href') == 'https://github.com/bswiderski-code/nois/releases/latest/download/Nois.dmg'
        page.keyboard.press('Tab')
        assert link.evaluate("a => a === document.activeElement && getComputedStyle(a).outlineStyle === 'solid'")
        why_link = page.get_by_role('link', name='Why would I want to remove music?', exact=True)
        primary, secondary = link.bounding_box(), why_link.bounding_box()
        assert abs(primary['width'] - secondary['width']) < 1
        assert abs(primary['x'] - secondary['x']) < 1
        assert primary['y'] + primary['height'] < secondary['y']
        page.screenshot(path=out / f'{label}.png', full_page=True)
        page.keyboard.press('Tab')
        assert why_link.evaluate('a => a === document.activeElement')
        if label == 'narrow':
            page.emulate_media(reduced_motion='reduce')
            assert page.evaluate("getComputedStyle(document.documentElement).scrollBehavior === 'auto'")
            assert page.locator('.signal-trace').evaluate("path => getComputedStyle(path).animationName") == 'none'
        page.keyboard.press('Enter')
        assert page.evaluate('location.hash') == '#why'
        page.locator('#why').wait_for(state='visible')
        page.wait_for_function("() => document.getElementById('why').getBoundingClientRect().top < innerHeight / 2 && scrollY > 0")
        page.screenshot(path=out / f'{label}-expanded.png', full_page=True)
        page.go_back()
        assert not page.locator('#why').is_visible()
        if label == 'desktop' and '--download' in sys.argv[3:]:
            with page.expect_download() as event:
                link.click()
            assert event.value.suggested_filename == 'Nois.dmg'
            event.value.save_as(out / 'Nois.dmg')
        assert not errors and not bad, (errors, bad)
        print(f'{label}: hierarchy, assets, focus and overflow passed')
        page.close()
