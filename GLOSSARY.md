# Patreon to Audiobookshelf

This tool copies the audio of one patron's Patreon posts into an Audiobookshelf podcast library. It exists because Patreon gives no feed for posts that carry embedded video.

## Language

### Patreon

**Campaign**:
One creator's page on Patreon, to which the patron has a paid membership.
_Avoid_: Creator, channel, Patreon

**Post**:
One item that a creator publishes in a Campaign. A Post has a title, text, a publish date, and zero or more Media Items.

**Media Item**:
One playable video or audio in a Post, on any host (Vimeo, YouTube, Patreon).
_Avoid_: Video, embed, attachment

**Locked Post**:
A Post that the patron's tier cannot open. A Locked Post is not a failure.
_Avoid_: Paywalled post, inaccessible post

### Audiobookshelf

**Show**:
One podcast in the Audiobookshelf library. Each Campaign maps to one Show. A Show can also hold Episodes that did not come from Patreon.
_Avoid_: Podcast, feed, series

**Episode**:
One audio file in a Show. The tool makes one Episode from each Media Item. The Episode date is the date the Post was published on Patreon.
_Avoid_: File, track, download

### The tool

**Backfill**:
The first run for a Campaign, which makes an Episode from every Post back to the oldest.

**Archive**:
The library is an archive: after the tool makes an Episode, it does not change or delete it, even if the creator edits or deletes the Post.
