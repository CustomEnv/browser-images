# browser-images

Browser images for browser tests in CI: Xvfb + fluxbox + browser + driver, the driver
listens on `:4444` (WebDriver at the root path). No hub is needed, the image can be used as a
CI service container.

## Images

| Image | Build args                                                                                                                                 |
| --- |--------------------------------------------------------------------------------------------------------------------------------------------|
| `ghcr.io/customenv/chrome:<version>` | `CHROME_VERSION` — [Chrome for Testing](https://googlechromelabs.github.io/chrome-for-testing/) version, ChromeDriver has the same version |
| `ghcr.io/customenv/firefox:<version>` | `FIREFOX_VERSION` — [Firefox version](https://www.mozilla.org/firefox/releases/), `DRIVER_VERSION` — [geckodriver](https://github.com/mozilla/geckodriver/releases) version         |

Both images are built by the [Build browser images](.github/workflows/build.yml) workflow
(Actions → Run workflow): pick the browser, the version and the geckodriver version.

## Usage

```yaml
    services:
      chrome:
        image: ghcr.io/customenv/chrome:157.0.8103.78
        options: --privileged --memory=4g
        ports:
          - 4444:4444
```

```python
driver = Remote('http://127.0.0.1:4444', options=options)               # chrome
driver = Remote('http://127.0.0.1:4444/wd/hub', options=options)        # firefox
```

Environment: `SCREEN_RESOLUTION` (`1920x1080x24` by default), `DRIVER_ARGS` — extra driver flags.
