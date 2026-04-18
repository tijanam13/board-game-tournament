namespace Domen
{
    public class Igrac
    {
        public Clan Clan { get; set; }
        public decimal OstvareniPoeni { get; set; }
        public Rang Rang { get; set; }
        public List<Ucesce> ListaTurnira { get; set; } = new List<Ucesce>();

        public override string ToString()
        {
            if (Clan == null) return "Nepoznat igrač";

            return $"{Clan} - rang: {Rang}";
        }
    }
}
