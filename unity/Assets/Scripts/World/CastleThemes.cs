using System.Collections.Generic;

namespace SnowDuck.World
{
    // Castle exterior themes: wall, tower, ledge, flag accent, ground tint.
    public class CastleTheme
    {
        public string Id, Name, Wall, Tower, Ledge, Roof;
    }

    public static class CastleThemes
    {
        public static readonly List<CastleTheme> All = new()
        {
            new CastleTheme { Id = "classic", Name = "눈 성벽",   Wall = "#E4F0FB", Tower = "#D6E7F6", Ledge = "#F4F9FF", Roof = "#5B7DB1" },
            new CastleTheme { Id = "ice",     Name = "얼음 요새", Wall = "#BFE6FF", Tower = "#9FD4F7", Ledge = "#EAF7FF", Roof = "#2F86C1" },
            new CastleTheme { Id = "cabin",   Name = "통나무 산장", Wall = "#D9B98F", Tower = "#C4A075", Ledge = "#EFE0C8", Roof = "#8A5A33" },
            new CastleTheme { Id = "aurora",  Name = "오로라 성", Wall = "#3A4A63", Tower = "#2C3A50", Ledge = "#54677F", Roof = "#7FE3C3" },
            new CastleTheme { Id = "sakura",  Name = "벚꽃 성",   Wall = "#FBE4EC", Tower = "#F6CFDD", Ledge = "#FFF3F7", Roof = "#E58BB1" },
        };
    }
}
