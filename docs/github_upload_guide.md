# Upload to GitHub Using Only the Website (no terminal)

1. **Extract the ZIP first.** Right-click the downloaded ZIP and choose *Extract All* (Windows) or double-click it (Mac). You should see a folder containing `README.md`, `sql`, `docs` and `expected_output`.
2. **Sign in** at github.com (create a free account if you do not have one).
3. Click the **+** icon at the top right, then **New repository**.
4. **Repository name:** `brewroots-sql-sales-analytics` (or similar). **Description:** paste the short description from `docs/github_description.md`.
5. Choose **Public** (so recruiters can see it). **Do not** tick "Add a README" (you already have one). Click **Create repository**.
6. On the new empty repository page, click the link **uploading an existing file**.
7. Open the extracted project folder on your computer. Select **everything inside it** (`README.md`, `BrewRoots_Complete_Project.sql`, and the `sql`, `docs`, `expected_output` folders) and **drag and drop** them onto the GitHub page. Dragging folders keeps the folder structure. (The "choose your files" button may not accept folders in some browsers, so drag and drop is more reliable.)
8. Wait for all files to finish uploading. Scroll down, type a commit message such as `Add BrewRoots SQL analytics project`, keep **Commit directly to the main branch** selected, and click **Commit changes**.
9. Open the repository home page and check that `README.md` displays and the ER diagram renders. If a folder is missing, click **Add file > Upload files** and repeat step 7 for that folder.
10. Add topics: click the gear icon beside **About** on the right, paste the topics from `docs/github_description.md`, and save.
11. Copy the repository URL and add it to your resume and applications.

**Tip:** Before uploading, run the project once in SQL Server (see README, "How to Run") so you can honestly describe it as tested.
