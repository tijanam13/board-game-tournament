namespace Domen
{
    public class Moderator
    {
        public Clan Clan { get; set; }
        public string BrojSertifikata { get; set; }

        public override string ToString()
        {
            if (Clan == null) return "Nepoznat moderator";

            return $"{Clan} - broj sertifikata: {BrojSertifikata}";
        }
    }
}
