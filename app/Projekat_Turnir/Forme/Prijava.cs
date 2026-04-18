using BrokerBazePodataka;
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
    public partial class Prijava : Form
    {
        public Prijava()
        {
            InitializeComponent();
        }

        private void label1_Click(object sender, EventArgs e)
        {

        }

        private void linkRegistracija_LinkClicked(object sender, LinkLabelLinkClickedEventArgs e)
        {
            Registracija frmReg = new Registracija();

            this.Hide();

            frmReg.ShowDialog();

            this.Show();
        }

        private void btnPrijava_Click(object sender, EventArgs e)
        {

            if (string.IsNullOrWhiteSpace(txtKorisnickoIme.Text) || string.IsNullOrWhiteSpace(txtLozinka.Text))
            {
                MessageBox.Show("Molimo unesite korisničko ime i lozinku.", "Upozorenje",
                                MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            try
            {
                string user = txtKorisnickoIme.Text;
                string pass = txtLozinka.Text;

                Korisnik k = Broker.Instance.ProveriKorisnika(user, pass);

                if (k == null)
                {
                    DialogResult result = MessageBox.Show("Netačni podaci ili nalog ne postoji. Želite li da se registrujete?",
                                                          "Prijava neuspešna",
                                                          MessageBoxButtons.YesNo,
                                                          MessageBoxIcon.Question);

                    if (result == DialogResult.Yes)
                    {
                        Registracija frmReg = new Registracija();
                        this.Hide();
                        frmReg.ShowDialog();
                        this.Show();
                    }
                }

                else
                {
                    Sesija.UlogovaniKorisnik = k;

                    string ulogaNaziv = k.Uloga.ToString();

                    if (ulogaNaziv == "Igrac")
                    {
                        Sesija.TrenutniIgrac = Broker.Instance.VratiIgraca(k.Clan.Id);
                    }
                    else if (ulogaNaziv == "Moderator")
                    {
                        Sesija.TrenutniModerator = Broker.Instance.VratiModeratora(k.Clan.Id);

                    }
                    else if (ulogaNaziv == "Admin")
                    {

                    }

                    MessageBox.Show($"Dobrodošli, {k.Clan.Ime}! Vaša uloga je: {k.Uloga}",
                                    "Uspešna prijava", MessageBoxButtons.OK, MessageBoxIcon.Information);

                    GlavnaForma frmGlavna = new GlavnaForma();
                    this.Hide();

                    frmGlavna.ShowDialog();


                    this.Close();

                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška prilikom povezivanja sa bazom: " + ex.Message,
                                "Sistemska greška", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void Prijava_Load(object sender, EventArgs e)
        {

        }
    }
}
