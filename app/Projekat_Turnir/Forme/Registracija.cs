using Domen;
using BrokerBazePodataka;
using System.Drawing;
using System;
using System.Windows.Forms;

namespace Forme
{
    public partial class Registracija : Form
    {
        public Registracija()
        {
            InitializeComponent();

            cmbUloga.DataSource = Enum.GetValues(typeof(Uloga));
            cmbUloga.SelectedIndexChanged += cmbUloga_SelectedIndexChanged;

            cmbUloga.Format += (s, e) =>
            {
                if (e.ListItem is Uloga uloga)
                {
                    e.Value = uloga switch
                    {
                        Uloga.Igrac => "Igrač",
                        Uloga.Admin => "Admin",
                        Uloga.Moderator => "Moderator",
                        _ => uloga.ToString()
                    };
                }
            };
        }

        private void Registracija_Load(object sender, EventArgs e)
        {
            lblSpecificno.Text = "Specifičan podatak";
            txtSpecificno.Text = "";
            txtSpecificno.Enabled = false;
            txtSpecificno.BackColor = Color.LightGray;
            cmbUloga.SelectedIndex = -1;
        }

        private void cmbUloga_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (cmbUloga.SelectedIndex == -1)
            {
                lblSpecificno.Text = "Specifičan podatak";
                txtSpecificno.Text = "";
                txtSpecificno.Enabled = false;
                txtSpecificno.BackColor = Color.LightGray;
                return;
            }

            Uloga izabranaUloga = (Uloga)cmbUloga.SelectedItem;

            txtSpecificno.Enabled = true;
            txtSpecificno.ReadOnly = false;
            txtSpecificno.BackColor = Color.White;

            switch (izabranaUloga)
            {
                case Uloga.Igrac:
                    lblSpecificno.Text = "Početni rang";
                    txtSpecificno.Text = "Bronza";
                    txtSpecificno.ReadOnly = true;
                    txtSpecificno.BackColor = Color.LightGray;
                    break;

                case Uloga.Moderator:
                    lblSpecificno.Text = "Broj sertifikata";
                    txtSpecificno.Text = "";
                    break;

                case Uloga.Admin:
                    lblSpecificno.Text = "Broj ugovora";
                    txtSpecificno.Text = "";
                    break;
            }
        }

        private void btnRegistracija_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtIme.Text) ||
                string.IsNullOrWhiteSpace(txtPrezime.Text) ||
                string.IsNullOrWhiteSpace(txtBrojTelefona.Text) ||
                string.IsNullOrWhiteSpace(txtKorisnickoIme.Text) ||
                string.IsNullOrWhiteSpace(txtLozinka.Text) ||
                cmbUloga.SelectedIndex == -1)
            {
                MessageBox.Show("Sva polja su obavezna! Molimo popunite sve podatke pre registracije.",
                                "Nepotpuni podaci", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            if (string.IsNullOrWhiteSpace(txtSpecificno.Text))
            {
                MessageBox.Show($"Polje '{lblSpecificno.Text}' ne sme biti prazno!",
                                "Upozorenje", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            try
            {
                string ime = txtIme.Text;
                string prezime = txtPrezime.Text;
                string telefon = txtBrojTelefona.Text;
                string username = txtKorisnickoIme.Text;
                string lozinka = txtLozinka.Text;
                Uloga uloga = (Uloga)cmbUloga.SelectedItem;
                string specificniPodatak = txtSpecificno.Text;

                Broker.Instance.RegistrujNovogClana(ime, prezime, telefon, username, lozinka, uloga, specificniPodatak);

                MessageBox.Show("Uspešna registracija! Sada se možete ulogovati.", "Uspeh", MessageBoxButtons.OK, MessageBoxIcon.Information);
                ObrisiPolja();
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Greška pri registraciji", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void ObrisiPolja()
        {
            txtIme.Clear();
            txtPrezime.Clear();
            txtBrojTelefona.Clear();
            txtKorisnickoIme.Clear();
            txtLozinka.Clear();
            txtSpecificno.Clear();
            cmbUloga.SelectedIndex = -1;

            lblSpecificno.Text = "Specifičan podatak";
            txtSpecificno.Enabled = false;
            txtSpecificno.BackColor = Color.LightGray;
        }
    }
}