namespace Domen
{
    public class Partija
    {
        public Turnir Turnir { get; set; }
        public int RedniBroj { get; set; }
        public decimal Trajanje { get; set; }
        public Igrac Igrac1 { get; set; }
        public Igrac Igrac2 { get; set; }
        public decimal PoeniIgrac1 { get; set; }
        public decimal PoeniIgrac2 { get; set; }

        public override string ToString()
        {
            string nazivTurnira = Turnir?.Naziv ?? "Nepoznat turnir";

            if (Igrac1 == null || Igrac2 == null)
                return $"[{nazivTurnira}] Partija br. {RedniBroj} (Učesnici nisu učitani)";

            return $"[{nazivTurnira}] Partija {RedniBroj}: {Igrac1} vs {Igrac2} ({PoeniIgrac1} : {PoeniIgrac2})";
        }
    }
}
