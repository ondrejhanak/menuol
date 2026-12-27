# Menu Olomouc

Simple helper app that fetches local lunch menu specials in my home city Olomouc. Aggregator site [olomouc.cz](https://www.olomouc.cz/poledni-menu/) does not expose API, so app has to fetch HTML page, parse DOM and show results in a digestible way. On top of plain display, there is possibility to search and favorite places.

Project was created for personal usage.


## Tech

- Swift 6 language
- SwiftUI, `@Observable` and MVVM-C architecture
- [Kanna](https://github.com/tid-kijyun/Kanna) package for HTML parsing
- Manual protocols based constructor injection
- Makefile for running `swiftlint`, `swiftformat`, tests and more
- `automatic` code signing setup because of personal nature of the project
- Czech and English localization in a string catalog, with English as the fallback
- Unit tests in Swift Testing, checked by mutation: each test has to fail when a matching bug is put into the app code
- README screenshots taken by a UI test on live data, using `make screenshots`


## Preview

![Venue list](screenshot1.png) ![Menu items](screenshot2.png)
