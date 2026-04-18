using BrokerBazePodataka;
using Domen;

namespace Forme
{
    public partial class DodajIgru : Form
    {
        public DodajIgru()
        {
            InitializeComponent();
        }

        private void DodajIgru_Load(object sender, EventArgs e)
        {
            cmbOsnovnaIgra.Enabled = false;
            checkEkspanzija.Checked = false;

            cmbOsnovnaIgra.DropDownStyle = ComboBoxStyle.DropDownList;
        }

        private void chbJesteEkspanzija_CheckedChanged(object sender, EventArgs e)
        {
            if (checkEkspanzija.Checked)
            {
                try
                {
                    cmbOsnovnaIgra.Enabled = true;
                    cmbOsnovnaIgra.DataSource = Broker.Instance.VratiSveIgre();
                    cmbOsnovnaIgra.SelectedIndex = -1;
                }
                catch (Exception ex)
                {
                    MessageBox.Show(ex.Message);
                }
            }
            else
            {
                cmbOsnovnaIgra.Enabled = false;
                cmbOsnovnaIgra.DataSource = null;
            }
        }



        private void ObrisiPolja()
        {
            txtNaziv.Clear();
            txtKategorija.Clear();
            checkEkspanzija.Checked = false;
            cmbOsnovnaIgra.DataSource = null;
            cmbOsnovnaIgra.Enabled = false;
        }

        private void btnSacuvaj_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtNaziv.Text))
            {
                MessageBox.Show("Naziv igre je obavezan podatak.");
                return;
            }

            if (checkEkspanzija.Checked && cmbOsnovnaIgra.SelectedItem == null)
            {
                MessageBox.Show("Molimo izaberite osnovnu igru za ovu ekspanziju.");
                return;
            }

            try
            {
                Igra novaIgra = new Igra
                {
                    Naziv = txtNaziv.Text,
                    Kategorija = txtKategorija.Text
                };

                if (checkEkspanzija.Checked)
                {
                    novaIgra.OsnovnaIgra = (Igra)cmbOsnovnaIgra.SelectedItem;
                }
                else
                {
                    novaIgra.OsnovnaIgra = null;
                }

                Broker.Instance.SacuvajIgru(novaIgra);

                MessageBox.Show($"Igra '{novaIgra.Naziv}' je uspešno sačuvana!", "Uspeh", MessageBoxButtons.OK, MessageBoxIcon.Information);
                ObrisiPolja();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška pri čuvanju: " + ex.Message);
            }
        }
    }
}