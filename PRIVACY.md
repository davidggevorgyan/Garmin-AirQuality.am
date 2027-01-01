# Privacy notice

For the unofficial Air Quality app for Garmin watches. Last updated: 1 January 2027.

The app has no accounts, ads or analytics, and its developer runs no server. The app
sends nothing to the developer.

## Location

The app uses your location to find the monitoring stations closest to you. It takes the
watch's last GPS position or the weather location from your phone, and asks for a new
GPS fix while it is open. The comparison happens on the watch. **Your coordinates are
not sent to airquality.am.**

## What airquality.am receives

The app downloads readings from [airquality.am](https://airquality.am) through your
phone, when you open it or refresh, and about every 30 minutes in the background.
airquality.am can see:

- which stations were requested, which **shows roughly where you are**;
- your IP address;
- the app's name and version and your watch model;
- the language of the readings (English, Russian or Armenian), and the time of the request.

airquality.am is a separate service. This project doesn't control what it records or
how long it keeps it.

## What stays on the watch

The app saves your last result, including the location it was calculated for, and your
language choice. Removing the app deletes them.

Other apps and watch faces on your watch can read the air quality value published for
the watch face field. It doesn't include your location.

## Stopping it

Remove the app from your watch to stop all requests, including background ones.

## Garmin

Garmin's own services, including Garmin Connect, follow
[Garmin's privacy policy](https://www.garmin.com/privacy/connect/). Garmin may give the
developer crash reports containing technical details such as the watch model and where
in the code the app failed.

## Questions

[Open an issue](https://github.com/davidggevorgyan/Garmin-AirQuality.am/issues). Issues
are public, so don't include personal details.
