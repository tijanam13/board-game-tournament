using Domen;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Forme
{
    public partial class GlavnaForma : Form
    {
        public GlavnaForma()
        {
            InitializeComponent();
        }

        private void GlavnaForma_Load(object sender, EventArgs e)
        {
            PodesiMeniNaOsnovuUloge();
        }

        private void PodesiMeniNaOsnovuUloge()
        {
            if (Sesija.UlogovaniKorisnik != null && Sesija.UlogovaniKorisnik.Clan != null)
            {
                string ime = Sesija.UlogovaniKorisnik.Clan.Ime;
                string prezime = Sesija.UlogovaniKorisnik.Clan.Prezime;
                string uloga = Sesija.UlogovaniKorisnik.Uloga.ToString();


                toolStripStatusLabel1.Text = $"Prijavljeni korisnik: {ime} {prezime} | Uloga: {uloga}";
            }

            Uloga trenutnaUloga = Sesija.UlogovaniKorisnik.Uloga;

            if (trenutnaUloga == Uloga.Igrac)
            {
                menuIgraDodaj.Visible = false;
                menuIgraUpravljaj.Visible = false;
                menuDodajTurnir.Visible = false;
                menuClanDodaj.Visible = false;
                menuUcescePrikaziModerator.Visible = false;
            }

            if (trenutnaUloga == Uloga.Moderator)
            {
                menuUcescePrikaziIgraci.Visible = false;
                menuStatistika.Visible = false;
                menuIgraDodaj.Visible = false;
                menuIgraUpravljaj.Visible = false;
                menuClanDodaj.Visible = false;

            }

            if (trenutnaUloga == Uloga.Admin)
            {
                menuStatistika.Visible = false;
                menuUcescePrikaziIgraci.Visible = false;
                menuUcescePrikaziModerator.Visible = false;
                menuUcesce.Visible = false;


            }
        }



        private void menuIgraDodaj_Click(object sender, EventArgs e)
        {

            DodajIgru forma = new DodajIgru();

            forma.ShowDialog();


        }

        private void menuIgraPrikazi_Click(object sender, EventArgs e)
        {
            PrikazIgara forma = new PrikazIgara();

            forma.ShowDialog();
        }

        private void menuIgraUpravljaj_Click(object sender, EventArgs e)
        {
            UpravljajIgrom forma = new UpravljajIgrom();

            forma.ShowDialog();
        }

        private void menuDodajTurnir_Click(object sender, EventArgs e)
        {
            DodajTurnir forma = new DodajTurnir();

            forma.ShowDialog();
        }

        private void menuPrikaziTurnir_Click(object sender, EventArgs e)
        {
            PrikazTurnira forma = new PrikazTurnira();

            forma.ShowDialog();
        }

        private void dodajToolStripMenuItem_Click(object sender, EventArgs e)
        {
            DodajClana forma = new DodajClana();

            forma.ShowDialog();
        }

        private void prikažiToolStripMenuItem_Click(object sender, EventArgs e)
        {
            PrikazClanova forma = new PrikazClanova();

            forma.ShowDialog();
        }

        private void prikažiToolStripMenuItem1_Click(object sender, EventArgs e)
        {
            PrikazUcescaIgraca forma = new PrikazUcescaIgraca();

            forma.ShowDialog();
        }

        private void prikažiModeratorToolStripMenuItem_Click(object sender, EventArgs e)
        {
            PrikazUcescaModeratora forma = new PrikazUcescaModeratora();

            forma.ShowDialog();
        }

        private void btnOdlogujSe_Click(object sender, EventArgs e)
        {
            DialogResult dr = MessageBox.Show("Da li ste sigurni da želite da se odjavite?",
                                             "Odjava", MessageBoxButtons.YesNo, MessageBoxIcon.Question);

            if (dr == DialogResult.Yes)
            {
                Sesija.ResetujSesiju();
                toolStripStatusLabel1.Text = "Nema prijavljenog korisnika";


                System.Diagnostics.Process.Start(Application.ExecutablePath);
                Application.Exit();
            }
        }

        private void statistikaToolStripMenuItem_Click(object sender, EventArgs e)
        {
            StatistikaIgraca forma = new StatistikaIgraca();

            forma.ShowDialog();
        }
    }
}
