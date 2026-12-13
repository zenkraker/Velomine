using Velomine.Server.Features.Training;

namespace Velomine.Server.Tests.Training;

/// <summary>A sentence read into long-term goals (docs/training-models.md, G2): words, numbers with units, the conflict, what cannot be used.</summary>
public sealed class GoalSentenceReaderTests
{
    [Theory]
    [InlineData("I want to ride faster", "faster")]
    [InlineData("Voglio andare più forte", "faster")]
    [InlineData("I want to get fitter", "fitter")]
    [InlineData("Voglio essere più in forma", "fitter")]
    [InlineData("I want to build endurance", "endurance")]
    [InlineData("Voglio pedalare più a lungo", "endurance")]
    public void GoalSentenceReader_ShouldReadTheKind_WhenTheSentenceIsEnglishOrItalian(string text, string kind)
    {
        var sentence = GoalSentenceReader.Read(text);

        Assert.Equal([kind], sentence.Kinds);
        Assert.Empty(sentence.Conflicts);
        Assert.Empty(sentence.CouldNotUse);
    }

    [Fact]
    public void GoalSentenceReader_ShouldReadEveryKindInOrder_WhenTheSentenceNamesThree() =>
        Assert.Equal(["fitter", "faster", "endurance"], GoalSentenceReader.Read("faster, fitter and more endurance please").Kinds);

    [Theory]
    [InlineData("I want to ride faster but with less time")]
    [InlineData("Voglio andare più forte ma con meno tempo")]
    public void GoalSentenceReader_ShouldReportFasterLessTime_WhenTheSentenceHoldsBothSides(string text)
    {
        var sentence = GoalSentenceReader.Read(text);

        Assert.Equal(["faster"], sentence.Kinds);
        Assert.Equal(["faster_less_time"], sentence.Conflicts);
    }

    [Theory]
    [InlineData("I want to ride faster")]
    [InlineData("I have less time")]
    public void GoalSentenceReader_ShouldReportNoConflict_WhenTheSentenceHoldsOnlyOneSide(string text) =>
        Assert.Empty(GoalSentenceReader.Read(text).Conflicts);

    // "not" and its contractions, then the words of the wish: four words after the negation are covered, up to a "but".
    [Theory]
    [InlineData("I don't want to ride faster", "")]
    [InlineData("I do not want to be faster", "")]
    [InlineData("Non voglio andare piu veloce", "")]
    [InlineData("not faster but fitter", "fitter")]
    [InlineData("I don't want to ride faster, I want to get fitter", "fitter")]
    public void GoalSentenceReader_ShouldNotReadTheWish_WhenTheSentenceSaysNoToIt(string text, string kind)
    {
        var sentence = GoalSentenceReader.Read(text);

        Assert.Equal(kind == "" ? [] : new[] { kind }, sentence.Kinds);
    }

    [Theory]
    [InlineData("I want to lose some weight", "lose some weight")]
    [InlineData("Voglio perdere peso", "perdere peso")]
    public void GoalSentenceReader_ShouldReturnCouldNotUse_WhenTheWishIsNotAGoalVelomineCanPlan(string text, string phrase)
    {
        var sentence = GoalSentenceReader.Read(text);

        Assert.Empty(sentence.Kinds);
        Assert.Equal([phrase], sentence.CouldNotUse);
    }

    [Fact]
    public void GoalSentenceReader_ShouldKeepTheGoalAndNameTheRest_WhenOnlyPartOfTheSentenceIsUsable()
    {
        var sentence = GoalSentenceReader.Read("lose 5 kg and ride faster");

        // The 5 kg is not a target: kilograms are another unit.
        Assert.Equal(["faster"], sentence.Kinds);
        Assert.Empty(sentence.Targets);
        Assert.Equal(["lose"], sentence.CouldNotUse);
    }

    [Theory]
    [InlineData("ride faster, 310 W", "faster", 310)]
    [InlineData("andare più forte, 310 watt", "faster", 310)]
    [InlineData("ride 120 km", "endurance", 120_000)]
    [InlineData("pedalare 120,5 chilometri", "endurance", 120_500)]
    [InlineData("get to 60 CTL", "fitter", 60)]
    public void GoalSentenceReader_ShouldReadTheTargetInSiUnits_WhenTheNumberHasAUnit(string text, string kind, double target)
    {
        var sentence = GoalSentenceReader.Read(text);

        Assert.Equal([kind], sentence.Kinds);
        Assert.Equal(target, sentence.Targets[kind]);
    }

    [Fact]
    public void GoalSentenceReader_ShouldApplyANumberWithoutAUnit_WhenOneGoalIsNamed() =>
        Assert.Equal(310, GoalSentenceReader.Read("I want to ride faster, 310").Targets["faster"]);

    [Fact]
    public void GoalSentenceReader_ShouldGiveTheUnitsToTheirGoals_WhenTheSentenceNamesTwo()
    {
        var sentence = GoalSentenceReader.Read("ride faster and 120 km");

        Assert.Equal(["faster", "endurance"], sentence.Kinds);
        Assert.Equal(120_000, Assert.Single(sentence.Targets).Value);
    }

    [Fact]
    public void GoalSentenceReader_ShouldLeaveTheNumberOut_WhenTwoGoalsAreNamed() =>
        Assert.Empty(GoalSentenceReader.Read("faster and fitter, 300").Targets);

    [Fact]
    public void GoalSentenceReader_ShouldLeaveTheYearOut_WhenTheSentenceSaysWhen() =>
        Assert.Empty(GoalSentenceReader.Read("I want to ride faster by 2027").Targets);

    [Fact]
    public void GoalSentenceReader_ShouldIgnoreATarget_WhenItIsBeyondTheLimitOfItsKind() =>
        Assert.Empty(GoalSentenceReader.Read("ride faster, 9000 W").Targets);
}
