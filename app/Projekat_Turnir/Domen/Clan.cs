namespace Domen
{
    public class Clan
    {
        public int Id { get; set; }
        public string Ime { get; set; }
        public string Prezime { get; set; }
        public string BrojTelefona { get; set; }
        public DateTime DatumUclanjenja { get; set; }


        public override string ToString()
        {
            return $"{Ime} {Prezime}";
        }
    }
}
