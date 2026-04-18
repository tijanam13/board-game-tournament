using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domen
{
    public class AdminPrikaz
    {
        public int Id { get; set; }
        public string ImePrezime { get; set; }
        public string BrojUgovora { get; set; }
        public string KorisnickoIme { get; set; }
        public Administrator OriginalniObjekat { get; set; }
    }

    public class ModeratorPrikaz
    {
        public int Id { get; set; }
        public string ImePrezime { get; set; }
        public string BrojSertifikata { get; set; }
        public string KorisnickoIme { get; set; }
        public Moderator OriginalniObjekat { get; set; }
    }

    public class IgracPrikaz
    {
        public int Id { get; set; }
        public string ImePrezime { get; set; }
        public Rang Rang { get; set; }
        public decimal OstvareniPoeni { get; set; }
        public DateTime DatumUclanjenja { get; set; }
        public string KorisnickoIme { get; set; }
        public Igrac OriginalniObjekat { get; set; }
    }
}