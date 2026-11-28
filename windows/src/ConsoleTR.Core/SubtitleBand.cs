namespace ConsoleTR.Core;

/// <summary>
/// Every caption has its own box, so translations placed next to each line, or a band that
/// followed the captions, moved around the screen. Caption translations share one band fixed at
/// the bottom of the frame; only its text changes. Mirrors the band in macos/Sources/Controller.swift.
/// </summary>
public static class SubtitleBand
{
    /// <summary>
    /// Captions sit in the lower part and start left of centre, whether centred or left-aligned.
    /// Widgets on the right, such as a phone card or dialogue choices, do not.
    /// </summary>
    public static bool InCaptionArea(NormRect box) => box.MidY >= 0.6 && box.MinX < 0.5;

    /// <summary>
    /// In whole-window detection only the caption area is read. Text elsewhere (signs, a phone
    /// card, map labels, menus) replaced the caption with unrelated text, or covered the screen
    /// with overlays once a fast engine translated all of it.
    /// </summary>
    public static IReadOnlyList<Detection> Captions(IReadOnlyList<Detection> lines, bool automatic) =>
        automatic ? lines.Where(l => InCaptionArea(l.Box)).ToList() : lines;

    /// <summary>
    /// Text read where captions sit goes to the band, including objectives shown there (GTA).
    /// In picked regions the caption region decides and objectives keep their own overlay.
    /// </summary>
    public static bool Holds(Track track, bool automatic) =>
        automatic ? InCaptionArea(track.Line.Box) : track.Line.Role == TextRole.Subtitle;

    /// <summary>
    /// The newest translated caption. While the next caption is still being translated, the
    /// previous one stays instead of an older line flashing in between.
    /// </summary>
    public static Track? Pick(IEnumerable<Track> all, bool automatic) =>
        all.Where(t => Holds(t, automatic) && t.Value is not null).MaxBy(t => t.Since);
}
