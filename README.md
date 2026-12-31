# GithubTrendings
This welcome package for RAD Studio showcases a list of trending repositories (Pascal by default) for the day, week, month, or year on the welcome page. (RAD Studio 12 and above only)

This plugin keeps you updated on the community's latest achievements without the need to open a browser and search on the GitHub trendings page.

## Key Features:
- Load trending repositories on the welcome page: Pascal, C/C++, SQL, C#, Python, Rust, Java, JavaScript, TypeScript, Go, or Any for all languages.
- Sorted by star count, most stars first or fewest first (sort button).
- Add or remove favorite repositories (heart button or right-click on a repository).
- Options for different periods: Daily, Weekly, Monthly, and Yearly.
- Top 10 list for all periods.
- Git Clone(& try to open the project) - **Git.exe must be installed** and available in the PATH or selected in the settings.
- All network, JSON and image work runs in a separate process (`GitHubTrendingFetcher.exe`), so a slow or failing request does not affect the IDE.
- The last result is shown immediately while the new one is loading.

## Installation
1. Open `GitHubTrendingGroup.groupproj` in RAD Studio.
2. Select the platform of your IDE (Win32, or Win64 for the 64-bit IDE) in both projects.
3. Right-click the project group and choose **Build All**. The package and `GitHubTrendingFetcher.exe` must end up in the same folder (by default `$(BDSCOMMONDIR)\Bpl`, or `Bpl\Win64`).
4. Right-click `GitHubTrendingPlugin` and choose **Install**.
 
## Screenshots

<img src="https://github.com/user-attachments/assets/9c4955e0-7e0d-428d-a6a0-c0aa7f40a3c7" alt="image" height="600" width="400">
<img src="https://github.com/user-attachments/assets/cb564d3e-45db-4e3b-81d9-592ead1a40e7" alt="image" height="600" width="400">


## Favorites, Git Clone(**Git.exe must be installed**) and try to open the downloaded project in the IDE.
![image](https://github.com/user-attachments/assets/ed73f2b0-0c27-43d9-b172-96b3f93484c9)

### Demo Video(**Git.exe must be installed**)

![](https://github.com/AliDehbansiahkarbon/GithubTrendings/blob/master/Resources/CloneDemo.gif)




<hr>
<p align="center">
<img src="https://i0.wp.com/blogs.embarcadero.com/wp-content/uploads/2022/11/dlogonew-5582740.png?resize=254%2C242&ssl=1" alt="Delphi">
</p>
<h5 align="center">
Made with :heart: on Delphi
</h5>




