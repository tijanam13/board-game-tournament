namespace Domen
{
    public class Administrator
    {
        public Clan Clan { get; set; }
        public string BrojUgovora { get; set; }

        public override string ToString()
        {
            if (Clan == null) return "Nepoznat administrator";

            return $"{Clan} - broj ugovora: {BrojUgovora}";

        }
    }
}
