using System.Collections.Generic;

namespace SnowDuck.Core
{
    public enum NationId { Duck, Bear, Cat, Penguin }
    public enum MoldId { Duck, Rabbit, Bear, Cat, Penguin, Snowman, GoldDuck }
    public enum SeasonPhase { Build, Preview, War }

    public class Nation
    {
        public NationId Id; public string Name; public string ColorHex;
        public float CraftSpeed, Durability, Accuracy, RareChance, MeltRate;
    }

    public class Mold
    {
        public MoldId Id; public string Name; public float CraftSeconds;
        public int Cost; public int Power;
    }

    public static class GameData
    {
        public static readonly Dictionary<NationId, Nation> Nations = new()
        {
            { NationId.Duck,    new Nation { Id = NationId.Duck,    Name = "오리국",   ColorHex = "#F5C542", CraftSpeed = 1.2f, Durability = 1.0f, Accuracy = 1.0f,  RareChance = 1.0f, MeltRate = 1.0f } },
            { NationId.Bear,    new Nation { Id = NationId.Bear,    Name = "곰국",     ColorHex = "#A9744F", CraftSpeed = 1.0f, Durability = 1.3f, Accuracy = 1.0f,  RareChance = 1.0f, MeltRate = 1.0f } },
            { NationId.Cat,     new Nation { Id = NationId.Cat,     Name = "고양이국", ColorHex = "#9B7ED9", CraftSpeed = 1.0f, Durability = 1.0f, Accuracy = 1.15f, RareChance = 1.0f, MeltRate = 1.0f } },
            { NationId.Penguin, new Nation { Id = NationId.Penguin, Name = "펭귄국",   ColorHex = "#6FB7E9", CraftSpeed = 1.0f, Durability = 1.0f, Accuracy = 1.0f,  RareChance = 1.1f, MeltRate = 0.6f } },
        };

        public static readonly Dictionary<MoldId, Mold> Molds = new()
        {
            { MoldId.Duck,     new Mold { Id = MoldId.Duck,     Name = "오리 틀",     CraftSeconds = 600,   Cost = 10,   Power = 10 } },
            { MoldId.Rabbit,   new Mold { Id = MoldId.Rabbit,   Name = "토끼 틀",     CraftSeconds = 1800,  Cost = 25,   Power = 16 } },
            { MoldId.Bear,     new Mold { Id = MoldId.Bear,     Name = "곰 틀",       CraftSeconds = 3600,  Cost = 60,   Power = 30 } },
            { MoldId.Cat,      new Mold { Id = MoldId.Cat,      Name = "고양이 틀",   CraftSeconds = 3600,  Cost = 60,   Power = 28 } },
            { MoldId.Penguin,  new Mold { Id = MoldId.Penguin,  Name = "펭귄 틀",     CraftSeconds = 7200,  Cost = 120,  Power = 45 } },
            { MoldId.Snowman,  new Mold { Id = MoldId.Snowman,  Name = "눈사람 틀",   CraftSeconds = 14400, Cost = 300,  Power = 90 } },
            { MoldId.GoldDuck, new Mold { Id = MoldId.GoldDuck, Name = "황금 오리 틀", CraftSeconds = 43200, Cost = 1200, Power = 260 } },
        };

        public const int CastleCols = 6;
        public const int CastleRows = 4;
        public const int MaxIce = 3;
        public static readonly float[] IceBonus = { 1f, 1.5f, 2.2f, 3.2f };

        public static SeasonPhase PhaseFor(System.DateTime date)
        {
            return date.DayOfWeek switch
            {
                System.DayOfWeek.Friday => SeasonPhase.Preview,
                System.DayOfWeek.Saturday or System.DayOfWeek.Sunday => SeasonPhase.War,
                _ => SeasonPhase.Build,
            };
        }
    }
}
