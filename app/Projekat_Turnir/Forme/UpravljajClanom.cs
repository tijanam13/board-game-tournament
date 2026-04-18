using Domen;
using BrokerBazePodataka;
using System.Drawing;
using System;
using System.Windows.Forms;

namespace Forme
{
    public partial class UpravljajClanom : Form
    {
        private Korisnik k; 
        private PrikazClanova roditelj;
        private bool imaAktivnost = false;

        public UpravljajClanom(Korisnik korisnik, PrikazClanova roditeljskaForma)
        {
            InitializeComponent();
            this.k = korisnik;
            this.roditelj = roditeljskaForma;
        }

        private void UpravljajClanom_Load(object sender, EventArgs e)
        {
            txtLozinka.UseSystemPasswordChar = false;
            txtLozinka.PasswordChar = '\0';

            dtpDatumUclanjenja.Format = DateTimePickerFormat.Custom;
            dtpDatumUclanjenja.CustomFormat = "dd.MM.yyyy";

            cmbUloga.DataSource = Enum.GetValues(typeof(Uloga));
            cmbUloga.SelectedIndexChanged += cmbUloga_SelectedIndexChanged;

            imaAktivnost = Broker.Instance.ImaAktivnost(k.Clan.Id, k.Uloga);

            PopuniPolja();
            PostaviRezim("Pregled");

            this.ActiveControl = null;
        }

        private void PopuniPolja()
        {
            txtIme.Text = k.Clan.Ime;
            txtPrezime.Text = k.Clan.Prezime;
            txtBrojTelefona.Text = k.Clan.BrojTelefona;

            if (k.Clan.DatumUclanjenja > DateTime.MinValue)
            {
                dtpDatumUclanjenja.Value = k.Clan.DatumUclanjenja;
            }

            txtKorisnickoIme.Text = k.KorisnickoIme;
            txtLozinka.Text = k.Lozinka;
            cmbUloga.SelectedItem = k.Uloga;

            if (imaAktivnost)
            {
                lblUloga.Text = "Uloga zaključana (aktivnost postoji)";
                lblUloga.ForeColor = Color.Red;
            }
            else
            {
                lblUloga.Text = "Uloga:";
                lblUloga.ForeColor = Color.Black;
            }

            OsveziSpecificniPrikaz();
        }

        private void PostaviRezim(string rezim)
        {
            switch (rezim)
            {
                case "Pregled":
                    PostaviKontrole(false);
                    btnIzmeni.Enabled = true;
                    btnObrisi.Enabled = true;
                    btnSacuvaj.Enabled = false;
                    btnPotvrdiBrisanje.Enabled = false;
                    break;

                case "Izmena":
                    PostaviKontrole(true);
                    btnIzmeni.Enabled = false;
                    btnObrisi.Enabled = true; 
                    btnSacuvaj.Enabled = true;
                    btnPotvrdiBrisanje.Enabled = false;
                    break;

                case "Brisanje":
                    PopuniPolja(); 
                    PostaviKontrole(false);
                    btnIzmeni.Enabled = true; 
                    btnObrisi.Enabled = false;
                    btnSacuvaj.Enabled = false;
                    btnPotvrdiBrisanje.Enabled = true;
                    break;
            }
        }

        private void PostaviKontrole(bool edit)
        {
            txtIme.Enabled = txtPrezime.Enabled = txtBrojTelefona.Enabled = edit;
            txtKorisnickoIme.Enabled = txtLozinka.Enabled = edit;
            dtpDatumUclanjenja.Enabled = edit;

            cmbUloga.Enabled = edit && !imaAktivnost;

            if ((Uloga)cmbUloga.SelectedItem != Uloga.Igrac)
                txtSpecificniPodatak.Enabled = edit;
            else
                txtSpecificniPodatak.Enabled = false;
        }

        private void btnIzmeni_Click(object sender, EventArgs e)
        {
            PostaviRezim("Izmena");
        }

        private void btnObrisi_Click(object sender, EventArgs e)
        {
            if (imaAktivnost)
            {
                MessageBox.Show("Nije moguće obrisati člana koji ima zabeležene aktivnosti na turnirima!", "Upozorenje", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            PostaviRezim("Brisanje");
        }

        private void btnSacuvaj_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(txtIme.Text) || string.IsNullOrWhiteSpace(txtPrezime.Text))
                {
                    MessageBox.Show("Ime i prezime su obavezni!");
                    return;
                }

                string korIme = txtKorisnickoIme.Text.Trim();
                string lozinka = txtLozinka.Text.Trim();

                if (!string.IsNullOrEmpty(korIme) != !string.IsNullOrEmpty(lozinka))
                {
                    MessageBox.Show("Morate uneti i korisničko ime i lozinku istovremeno!");
                    return;
                }

                Broker.Instance.IzmeniClanaKompletno(
                    k.Clan.Id,
                    txtIme.Text.Trim(),
                    txtPrezime.Text.Trim(),
                    txtBrojTelefona.Text.Trim(),
                    dtpDatumUclanjenja.Value,
                    korIme,
                    lozinka,
                    cmbUloga.SelectedItem.ToString(),
                    txtSpecificniPodatak.Text.Trim()
                );

                MessageBox.Show("Izmene su uspešno sačuvane!");

                k.Clan.Ime = txtIme.Text.Trim();
                k.Clan.Prezime = txtPrezime.Text.Trim();
                k.Clan.BrojTelefona = txtBrojTelefona.Text.Trim();
                k.Clan.DatumUclanjenja = dtpDatumUclanjenja.Value;
                k.KorisnickoIme = korIme;
                k.Lozinka = lozinka;
                k.Uloga = (Uloga)cmbUloga.SelectedItem;

                roditelj.OsveziSveTabele();
                PostaviRezim("Pregled");
            }
            catch (Exception ex) { MessageBox.Show("Greška: " + ex.Message); }
        }

        private void btnPotvrdiBrisanje_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show($"Da li ste sigurni da želite da obrišete člana: {k.Clan.Ime} {k.Clan.Prezime}?",
                "Potvrda brisanja", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) == DialogResult.Yes)
            {
                try
                {
                    Broker.Instance.ObrisiClana(k.Clan.Id);
                    MessageBox.Show("Član je uspešno obrisan.");
                    roditelj.OsveziSveTabele();
                    this.Close();
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Greška pri brisanju: " + ex.Message);
                }
            }
        }

        private void cmbUloga_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (cmbUloga.SelectedItem != null) OsveziSpecificniPrikaz();
        }

        private void OsveziSpecificniPrikaz()
        {
            Uloga u = (Uloga)cmbUloga.SelectedItem;
            object podaci = Broker.Instance.VratiSpecificnePodatke(k.Clan.Id, u);

            if (u == Uloga.Igrac)
            {
                lblSpecificniPodatak.Text = "Rang - Poeni:";
                if (podaci is Tuple<string, string> t) txtSpecificniPodatak.Text = $"{t.Item1} - {t.Item2}";
                else txtSpecificniPodatak.Text = "Bronza - 0";
                txtSpecificniPodatak.Enabled = false;
            }
            else
            {
                lblSpecificniPodatak.Text = u == Uloga.Moderator ? "Broj sertifikata:" : "Broj ugovora:";
                txtSpecificniPodatak.Text = podaci?.ToString() ?? "";
                txtSpecificniPodatak.Enabled = btnSacuvaj.Enabled;
            }
        }
    }
}