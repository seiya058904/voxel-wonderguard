"""Exercise the exported local compendium with no server or internet."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright
dest = Path(__file__).resolve().parents[1]/"output/playwright"
dest.mkdir(parents=True,exist_ok=True)
with sync_playwright() as pw:
    shells = sorted((Path.home()/"AppData/Local/ms-playwright").glob("chromium_headless_shell-*/*/chrome-headless-shell.exe"))
    browser = pw.chromium.launch(executable_path=shells[-1] if shells else None)
    for width,height in [(1440,900),(390,844),(844,390)]:
        p=browser.new_page(viewport={"width":width,"height":height},offline=True)
        issues=[]
        p.on("pageerror", lambda exc: issues.append(str(exc)))
        p.on("requestfailed", lambda req: issues.append(req.url[:50]))
        p.goto(Path(sys.argv[1]).resolve().as_uri())
        p.wait_for_selector(".skin15")
        p.screenshot(path=dest/f"guide-{width}.png")
        for group,n in enumerate([92,56,8]):
            p.locator("nav button").nth(group).click()
            assert p.locator("nav button").nth(group).inner_text().endswith(str(n))
            assert p.locator(".card").count()==n
            assert p.evaluate("document.body.scrollWidth<=innerWidth")
            for i in [0,n-1]:
                p.locator(".card").nth(i).click()
                assert p.locator("dialog[open] .icon").count()==(5 if group==0 else 1)
                last=p.locator("dialog[open] .icon").last
                compact=group==0 and i==n-1
                assert last.evaluate("el=>getComputedStyle(el).backgroundSize")==("600% 500%" if compact else "700% 600%")
                if compact:
                    assert last.evaluate("el=>getComputedStyle(el).backgroundPosition")=="20% 100%"
                    assert "破阵" in p.locator("#focus").inner_text()
                assert p.evaluate("document.querySelector('dialog').scrollWidth<=document.querySelector('dialog').clientWidth+1")
                if i==0:p.screenshot(path=dest/f"guide-{width}-group{group}.png")
                p.keyboard.press("Escape")
        p.locator("input").fill("鮟鱇")
        assert p.locator(".card").count()==1
        p.locator(".card").click()
        assert '30%' in p.locator("#focus").inner_text()
        assert not issues,issues
        print(width, "offline all tabs, details and search passed")
        p.close()
    browser.close()
