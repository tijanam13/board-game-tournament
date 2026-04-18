namespace Domen
{
    public class Ucesce
    {
        public Turnir Turnir { get; set; }
        public Igrac Igrac { get; set; }
        public decimal UkupanBrojPoena { get; set; }
        public Plasman Plasman { get; set; }

        public override string ToString()
        {
            string podaciIgraca = (Igrac != null && Igrac.Clan != null)
                ? $"{Igrac.Clan.Ime} {Igrac.Clan.Prezime} [{Igrac.Rang}]"
                : "Nepoznat igrač";

            string turnirIme = Turnir?.Naziv ?? "nepoznatom";

            return $"{podaciIgraca} na {turnirIme} turniru - {Plasman} ({UkupanBrojPoena} poena)";
        }
    }
}
