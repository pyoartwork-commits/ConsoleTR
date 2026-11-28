using ConsoleTR.Core;

public class SubtitleBandTests
{
    private static Track Line(string text, NormRect box, double since, string? value = "TR") =>
        new(new Detection(TextRole.Subtitle, text, box), value is null ? null : value + ": " + text, since);

    [Fact]
    public void BandShowsTheNewestTranslatedCaption()
    {
        var old = Line("Wait for me.", new NormRect(0.4, 0.86, 0.2, 0.03), 1);
        var current = Line("Follow me.", new NormRect(0.4, 0.86, 0.2, 0.03), 2);
        var untranslated = Line("Get in the car.", new NormRect(0.4, 0.86, 0.2, 0.03), 3, value: null);
        Assert.Same(current, SubtitleBand.Pick([old, current, untranslated], automatic: true));
    }

    [Fact]
    public void PreviousCaptionStaysWhileTheNextIsTranslated()
    {
        // A line that stays on screen must not flash in between two captions.
        var standing = Line("Stay with me.", new NormRect(0.4, 0.72, 0.2, 0.03), 0);
        var previous = Line("Hey, man, I spoke to Brian.", new NormRect(0.35, 0.86, 0.3, 0.03), 5);
        var next = Line("He says he wants to talk to you personally", new NormRect(0.3, 0.86, 0.4, 0.03), 6, value: null);
        Assert.Same(previous, SubtitleBand.Pick([standing, previous, next], automatic: true));
    }

    [Fact]
    public void TextAwayFromTheCaptionsIsNotRead()
    {
        // A sign mid-screen or a phone card on the right replaced the caption with unrelated text,
        // and map labels covered the screen with overlays.
        var caption = new Detection(TextRole.Subtitle, "Where are you going?", new NormRect(0.35, 0.86, 0.3, 0.03));
        var sign = new Detection(TextRole.Subtitle, "We need to talk.", new NormRect(0.45, 0.45, 0.1, 0.03));
        var phone = new Detection(TextRole.Subtitle, "Incoming Call...", new NormRect(0.82, 0.90, 0.08, 0.02));
        var quest = new Detection(TextRole.Objective, "Find the key", new NormRect(0.75, 0.2, 0.2, 0.03));
        var leftAligned = new Detection(TextRole.Subtitle, "Follow me.", new NormRect(0.08, 0.82, 0.19, 0.05));
        // A quest notification or map label away from the captions is not read either.
        Assert.Equal(new[] { caption, leftAligned }, SubtitleBand.Captions([caption, sign, phone, quest, leftAligned], automatic: true));
        // In picked regions every line of the caption region counts.
        Assert.Equal(5, SubtitleBand.Captions([caption, sign, phone, quest, leftAligned], automatic: false).Count);
    }

    [Fact]
    public void ObjectivesWhereCaptionsSitShareTheBand()
    {
        var goal = new Track(new Detection(TextRole.Objective, "Go to Lamar's house", new NormRect(0.4, 0.88, 0.2, 0.03)), "TR: Go to Lamar's house", 1);
        var quest = new Track(new Detection(TextRole.Objective, "Find the key", new NormRect(0.75, 0.2, 0.2, 0.03)), "TR: Find the key", 2);
        Assert.True(SubtitleBand.Holds(goal, automatic: true));
        Assert.False(SubtitleBand.Holds(quest, automatic: true));
        Assert.False(SubtitleBand.Holds(goal, automatic: false));
        Assert.Same(goal, SubtitleBand.Pick([goal, quest], automatic: true));
    }
}
