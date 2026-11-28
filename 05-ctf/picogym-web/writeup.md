# picoGym Web Exploitation Challenges

## Challenge 1: Cookies

* **Category:** Web Exploitation (HTTP Cookies Manipulation & Enumeration)

* **Objective:** Analyze how a web application uses HTTP cookies to track state and display content, then manipulate and enumerate the cookie values to uncover the hidden flag.

* **Pattern & Methodology:**
  When I opened the challenge website, I saw a simple cookie search page with a placeholder hint showing `snickerdoodle`. To understand how the server processes requests and decides what to display, I started with manual testing and inspection in browser DevTools before automating the discovery with Python.

1. **Observing Normal Behavior:** To see how the application handles input, I first entered some random text into the search bar, which triggered a red error banner: `"That doesn't appear to be a valid cookie."` Next, I searched for `snickerdoodle`, and the server redirected me to the `/check` endpoint with a positive result: `"I love snickerdoodle cookies!"` along with a green banner stating `"That is a cookie! Not very special though..."`. This phrasing hinted that a specific "special" cookie would reveal the flag.

2. **Inspecting Cookies in Browser DevTools:** Because HTTP is a stateless protocol, web servers rely on cookies to remember state between requests. I opened Chrome DevTools (`F12`), navigated to **Application → Cookies**, and inspected the storage for the challenge domain. I found a single cookie set by the server:

   * **Name:** `name`

   * **Value:** `0`

3. **Manual Manipulation & Discovering Sequential Indexing:** To see how the server reacts to client-side modifications, I double-clicked the cookie value in DevTools, changed it to `1`, and refreshed the page. The page updated to display a different type of cookie. I tested several more values manually (up to `5`, then `10`, and finally `100`). While `10` still returned a valid cookie name, `100` (and `99`) returned the red error message `"That doesn't appear to be a valid cookie."`.
   This confirmed two key things about the backend logic:

   * The server uses the `name` cookie value as a direct sequential index into an internal list of cookies.

   * The server trusts the client-supplied cookie value without validation or unpredictable tokens, making it vulnerable to simple enumeration.

4. **Automating Enumeration (`solve.py`):** Testing every index manually in DevTools would be slow and repetitive, and I did not know the exact length of the server's cookie list. Instead of hardcoding a magic number as an upper limit, I wrote a Python script (`solve.py`) using the `requests` library:

   * It prompts for the temporary challenge URL and targets the `/check` endpoint directly.

   * It runs a `while True` loop starting from `cookie_index = 0`, sending an HTTP `GET` request with the `Cookie: name=<cookie_index>` header (`cookies={"name": str(cookie_index)}`).

   * The loop stops automatically as soon as either the flag prefix (`academy{`) or the invalid-cookie error message appears in `response.text`.

5. **Finding & Verifying the Flag:** Running `solve.py` immediately found the flag at `name=18`. To verify the result visually, I also set `name=18` manually in Chrome DevTools and refreshed the page, which rendered the flag directly in the browser.

* **Execution Evidence (Terminal Output):**

  ```
  $ py 05-ctf/picogym-web/cookies/solve.py
  Enter the challenge URL (e.g., http://host:port): http://chatelaine.cylabacademy.net:36481
  [+] Found flag at cookie name=18!
  ...
  <p style="text-align:center; font-size:30px;"><b>Flag</b>: <code>academy{3v3ry1_l0v3s_c00k135_90a3a7cb}</code></p>
  ```

* **Solution:** Identified that the `/check` endpoint uses the `name` HTTP cookie as a sequential array index, and wrote `solve.py` to enumerate cookie values starting from `0` until the server returned the flag at `name=18`.

* **Flag:** `academy{3v3ry1_l0v3s_c00k135_90a3a7cb}`