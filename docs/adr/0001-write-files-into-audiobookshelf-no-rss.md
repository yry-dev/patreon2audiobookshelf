# Write files into the Audiobookshelf library; do not publish RSS

The project began as a server that publishes an RSS feed of a patron's Patreon video posts, for a podcast app to subscribe to. We decided to make no feed. The tool writes one tagged audio file for each Media Item into an Audiobookshelf podcast library folder, and Audiobookshelf does the playback, the progress sync, and the mobile apps.

A feed must give the player a direct media URL. Patreon's Vimeo embeds are segmented streams behind a session cookie, so a feed server would have to proxy or host the media, stay reachable all the time, and protect the feed with its own login. Files in a library need none of that: a scheduled job downloads them and stops.

## Consequences

- The tool depends on how Audiobookshelf reads local files: a flat folder for each Show, and Episode data from embedded tags only. The publish date comes from one date tag, which must be an ISO date.
- The tool holds no Audiobookshelf API token and starts no scan. The library is on a network share, and the Audiobookshelf log shows no file watcher events for files that the tool adds there. The library's own scheduled scan, set to run each hour, finds the new files. So an Episode can take up to one hour to appear. If that delay is too long, the tool can call the scan API.
- If a feed is necessary later, Audiobookshelf can publish one for a Show. This tool does not need to.
