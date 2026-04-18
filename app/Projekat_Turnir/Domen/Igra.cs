namespace Domen
{
    public class Igra
    {
        public int Id { get; set; }
        public string Naziv { get; set; }
        public string Kategorija { get; set; }
        public Igra OsnovnaIgra { get; set; }


        public override string ToString()
        {
            if (OsnovnaIgra != null && !string.IsNullOrEmpty(OsnovnaIgra.Naziv))
            {
                return $"{Naziv} [{Kategorija}] (Ekspanzija za: {OsnovnaIgra.Naziv})";
            }

            return $"{Naziv} [{Kategorija}]";
        }
    }
}
