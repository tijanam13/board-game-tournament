using Domen;
using System.Collections.Generic;

namespace Forme
{
    public static class Sesija
    {
        public static Korisnik UlogovaniKorisnik { get; set; }
        public static Igrac TrenutniIgrac { get; set; }
        public static Moderator TrenutniModerator { get; set; }
        public static List<Turnir> ModerisaniTurniri { get; set; }
        public static void ResetujSesiju()
        {
            UlogovaniKorisnik = null;
            TrenutniIgrac = null;
            TrenutniModerator = null;
            ModerisaniTurniri = null;
        }
    }
}