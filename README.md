# Standby-Web
Standby-Web replicates the iPhone's standby mode in a highly customizable, self-hostable HTML page.

> [!IMPORTANT]
> This webpage is **fully vibecoded** and I have no experience at all with HTML.
Currently the project itself is only in italian.

### Features
* Various widgets:
    - clock (analog, digital or digital-vertical)
    - weather (data from OpenMeteo)
    - calendar, with ability to add events
    - moon phase
    - memos, written and drawn
    - battery widget with charging status (currently only works when webpage is directly opened as a file in a web browser)
* Three fixed layouts:
    - sparse: freely place around the screen (single page only)
    - two columns: left column has space for the clock, right has space for other widgets
    - two pages: same as two columns layout but the columns are on two different pages
* Focus mode: a timer to remind you to finish your work
* Ability to customize widgets and background colours
* Anti burn-in for OLED displays
* Ability to self-host with a shell script (requires Python3)

> [!NOTE]
> If you'd like to have the webpage keep your device's display turned on, you can only do that by hosting the page. You can do so easily with the provided shell script, by running it in a terminal.
