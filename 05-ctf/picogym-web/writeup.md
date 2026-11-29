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

---

## Challenge 2: GET aHEAD

* **Category:** Web Exploitation (HTTP Methods & Response Headers)

* **Objective:** Inspect how a web server handles different HTTP request methods (`GET`, `POST`, and `HEAD`) on `index.php` and extract the flag hidden inside the HTTP response headers.

* **Pattern & Methodology:**
  Opening the challenge page displayed a simple interface with two buttons: **Choose Red** and **Choose Blue**. Clicking either button changed the page's background color accordingly. Because the challenge title (`GET aHEAD`) strongly hinted at HTTP verbs, I inspected the underlying network traffic to see how each button communicated with the server.

1. **Inspecting Network Traffic in DevTools:** I opened Chrome DevTools (`F12`), switched to the **Network** tab, and clicked each button while focusing on requests to the main server-side script (`index.php`), ignoring external styling resources like `bootstrap.min.css`. Checking the **Headers** panel for `index.php` revealed:

   * Clicking **Choose Red** sent an HTTP **`GET`** request to `index.php`.

   * Clicking **Choose Blue** sent an HTTP **`POST`** request to `index.php`.

2. **Going Beyond Browser UI Limitations:** The web interface only provided forms for `GET` and `POST`, meaning a standard browser click could not trigger other HTTP methods. Since the server's backend PHP logic clearly branched based on the incoming `REQUEST_METHOD`, I decided to test the **`HEAD`** method directly from the command line. Unlike `GET` or `POST`, a `HEAD` request asks the server to return only the HTTP response headers without a response body.

3. **Sending a `HEAD` Request with `curl`:** Using WSL (Ubuntu), I ran `curl -I` against `index.php`. The `-I` flag sends an HTTP `HEAD` request and prints all returned response headers. In the output, the server responded with `HTTP/1.1 200 OK` and included a custom `flag:` header containing the flag.

* **Execution Evidence (Terminal Output):**

  ```
  $ curl -I http://xebec.cylabacademy.net:47954/index.php
  HTTP/1.1 200 OK
  Date: Sun, 29 Nov 2026 15:31:37 GMT
  Server: Apache/2.4.38 (Debian)
  X-Powered-By: PHP/7.2.34
  flag: academy{r3j3ct_th3_du4l1ty_57f62d9}
  Content-Type: text/html; charset=UTF-8
  ```

* **Solution:** Observed in Chrome DevTools that `index.php` responds differently to `GET` and `POST` requests, then used `curl -I` to send an HTTP `HEAD` request and retrieve the flag from the custom `flag` response header.

* **Flag:** `academy{r3j3ct_th3_du4l1ty_57f62d9}`

---

## Challenge 3: SQLiLite

* **Category:** Web Exploitation (SQL Injection - Authentication Bypass & HTML Inspection)

* **Objective:** Bypass a vulnerable SQLite login form using SQL Injection (`SQLi`) to authenticate as `admin`, and inspect the resulting page to locate the hidden flag.

* **Pattern & Methodology:**
  Opening the challenge page displayed a standard login form with **Username** and **Password** fields. To understand how the backend processed credentials, I began with a normal test login before crafting a SQL injection payload.

1. **Observing Normal Behavior & Query Disclosure:** I first entered dummy credentials (such as `admin` and `1234`) and clicked **Login**. Although the login failed, `login.php` printed debug information directly on the page, revealing the exact SQL query executed on the server:
   `SELECT * FROM users WHERE name='admin' AND password='1234'`

2. **Identifying the SQL Injection Vulnerability:** Seeing the raw query confirmed that the backend concatenates user input directly into the SQL statement without sanitization or parameterized queries. Because the `name` value is wrapped in single quotes (`'...'`), I could break out of the string literal, inject a boolean condition that always evaluates to `TRUE`, and comment out the password verification.

3. **Crafting the Authentication Bypass Payload:** Targeting the `admin` user, I submitted `admin' OR 1=1 --` as the username (with any password, such as `1234`). The backend constructed and executed the following query:
   `SELECT * FROM users WHERE name='admin' OR 1=1 --' AND password='1234'`

   * `'` closes the `name` string literal early.

   * `OR 1=1` forces the `WHERE` condition to always evaluate to `TRUE`.

   * `--` starts a SQLite comment, causing the database to ignore the remaining `' AND password='1234'` clause.

4. **Locating the Hidden Flag in DevTools:** Submitting the payload bypassed authentication and displayed the message: `"Logged in! But can you see the flag, it is in plainsight."` Since no flag was visible on the rendered page, I opened Chrome DevTools (`F12`) and inspected the **Elements** tab. Inside the `<body>` tag, I found a `<p hidden>` element containing the complete flag.

* **Execution Evidence (Server Output & HTML Inspection):**

  ```text
  username: admin' OR 1=1 --
  password: 1234
  SQL query: SELECT * FROM users WHERE name='admin' OR 1=1 --' AND password='1234'

  Logged in! But can you see the flag, it is in plainsight.
  ```

  ```html
  <body>
    <pre>...</pre>
    <h1>Logged in! But can you see the flag, it is in plainsight.</h1>
    <p hidden>Your flag is: academy{L00k5_l1k3_y0u_solv3d_it_b57ed0cd}</p>
  </body>
  ```

* **Solution:** Exploited the unsanitized SQLite login query in `login.php` using the payload `admin' OR 1=1 --` to bypass authentication, then inspected the page source in Chrome DevTools to read the flag inside a `<p hidden>` element.

* **Flag:** `academy{L00k5_l1k3_y0u_solv3d_it_b57ed0cd}`