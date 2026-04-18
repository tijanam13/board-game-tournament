namespace Domen
{
    public class Korisnik
    {
        public Clan Clan { get; set; }
        public string KorisnickoIme { get; set; }
        public string Lozinka { get; set; }
        public Uloga Uloga { get; set; }

        public override string ToString()
        {
            if (Clan == null)
                return $"{KorisnickoIme} [{Uloga}]";

            return $"{Clan.Ime} {Clan.Prezime} ({KorisnickoIme}) [{Uloga}]";
        }
    }
}
