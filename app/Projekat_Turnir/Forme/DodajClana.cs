using Domen;
using BrokerBazePodataka;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;

namespace Forme
{
    public partial class DodajClana : Form
    {
        public DodajClana()
        {
            InitializeComponent();
            InicijalizujFormu();
        }

        private void InicijalizujFormu()
        {
            cmbUloga.DataSource = Enum.GetValues(typeof(Uloga));
            cmbUloga.SelectedIndex = -1;

            SakrijLoginPolja(false);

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

        private void DodajClana_Load(object sender, EventArgs e)
        {
            lblSpecificno.Text = "Specifična vrednost";
            txtSpecificno.Text = "";
            txtSpecificno.Enabled = false;
            cmbUloga.SelectedIndex = -1;
        }





        private void btnDodaj_Click(object sender, EventArgs e)
        {

            if (string.IsNullOrWhiteSpace(txtIme.Text) ||
                string.IsNullOrWhiteSpace(txtPrezime.Text) ||
                cmbUloga.SelectedIndex == -1 ||
                string.IsNullOrWhiteSpace(txtSpecificno.Text))
            {
                MessageBox.Show("Popunite osnovne podatke o članu i izaberite ulogu!", "Upozorenje", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            if (cbRegistruj.Checked)
            {
                if (string.IsNullOrWhiteSpace(txtKorisnickoIme.Text) || string.IsNullOrWhiteSpace(txtLozinka.Text))
                {
                    MessageBox.Show("Ako želite registraciju, morate uneti korisničko ime i lozinku!", "Upozorenje", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }
            }

            try
            {
                string ime = txtIme.Text.Trim();
                string prezime = txtPrezime.Text.Trim();
                string telefon = txtBrojTelefona.Text.Trim();
                DateTime datumUclanjenja = DateTime.Now;
                Uloga uloga = (Uloga)cmbUloga.SelectedItem;
                string specPodatak = txtSpecificno.Text.Trim();

                string username = cbRegistruj.Checked ? txtKorisnickoIme.Text.Trim() : null;
                string lozinka = cbRegistruj.Checked ? txtLozinka.Text.Trim() : null;

                Broker.Instance.SacuvajSveobuhvatnoClana(ime, prezime, telefon, datumUclanjenja, uloga, specPodatak, username, lozinka);

                MessageBox.Show("Član uspešno dodat!", "Uspeh", MessageBoxButtons.OK, MessageBoxIcon.Information);
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška: " + ex.Message);
            }
        }

        private void cmbUloga_SelectedIndexChanged(object sender, EventArgs e)
        {


            if (cmbUloga.SelectedIndex == -1)
            {
                lblSpecificno.Text = "Specifična vrednost";
                txtSpecificno.Text = "";
                txtSpecificno.Enabled = false;
                return;
            }

            txtSpecificno.Enabled = true;

            Uloga izabranaUloga = (Uloga)cmbUloga.SelectedItem;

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

        private void cbRegistruj_CheckedChanged(object sender, EventArgs e)
        {

            SakrijLoginPolja(cbRegistruj.Checked);
        }

        private void SakrijLoginPolja(bool vidljivo)
        {
            lblKorisnickoIme.Visible = vidljivo;
            txtKorisnickoIme.Visible = vidljivo;
            lblLozinka.Visible = vidljivo;
            txtLozinka.Visible = vidljivo;
        }





    }
}