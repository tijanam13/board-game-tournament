namespace Domen
{
    public class Turnir
    {
        public int Id { get; set; }
        public string Naziv { get; set; }
        public decimal NagradniFond { get; set; }
        public DateTime DatumOdrzavanja { get; set; }
        public Igra Igra { get; set; }
        public Moderator Moderator { get; set; }
        public List<Ucesce> ListaUcesnika { get; set; } = new List<Ucesce>();
        public List<Partija> ListaPartija { get; set; } = new List<Partija>();

        public override string ToString()
        {
            string nazivIgre = Igra?.Naziv ?? "Nepoznata igra";
            string datum = DatumOdrzavanja.ToString("dd.MM.yyyy");

            string podaciModeratora = Moderator?.Clan != null
                ? $"{Moderator.Clan.Ime} {Moderator.Clan.Prezime}"
                : "Nema moderatora";

            return $"{Naziv} ({nazivIgre}) - {datum} | Moderator: {podaciModeratora}";
        }
    }
}
