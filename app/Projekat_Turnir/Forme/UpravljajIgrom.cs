using BrokerBazePodataka;
using Domen;
using Microsoft.Data.SqlClient;
using System.Drawing;

namespace Forme
{
    public partial class UpravljajIgrom : Form
    {
        private int selektovanId = -1;

        public UpravljajIgrom()
        {
            InitializeComponent();
            this.Load += PromeniObrisiIgru_Load;
            checkEkspanzija.CheckedChanged += checkEkspanzija_CheckedChanged;
        }

        private void PromeniObrisiIgru_Load(object sender, EventArgs e)
        {
            OsveziSvePodatke();
            panelIgra.Visible = false;
        }

        private void OsveziSvePodatke()
        {
            try
            {
                dgvIgre.DataSource = Broker.Instance.VratiSveIgreZaPrikaz();

                if (dgvIgre.Columns.Contains("Id"))
                    dgvIgre.Columns["Id"].Visible = false;

                dgvIgre.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;


                if (dgvIgre.Columns.Contains("Naziv"))
                {
                    dgvIgre.Columns["Naziv"].FillWeight = 150;
                }

                dgvIgre.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
                dgvIgre.MultiSelect = false;
                dgvIgre.AllowUserToAddRows = false;
                dgvIgre.ReadOnly = true;

                cmbOsnovnaIgra.DataSource = null;
                cmbOsnovnaIgra.DataSource = Broker.Instance.VratiSveIgre();
                cmbOsnovnaIgra.DropDownStyle = ComboBoxStyle.DropDownList;
                cmbOsnovnaIgra.SelectedIndex = -1;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška pri osvežavanju podataka: " + ex.Message);
            }
        }

        private void btnZelimDaPromenim_Click(object sender, EventArgs e)
        {
            if (dgvIgre.SelectedRows.Count == 0) return;
            panelIgra.Visible = true;
            PostaviDostupnostPolja(true);
            PopuniPoljaIzTabele();
            btnPotvrdi.Text = "Sačuvaj izmene";
            btnPotvrdi.BackColor = Color.LightGreen;
        }

        private void btnZelimDaObrisem_Click(object sender, EventArgs e)
        {
            if (dgvIgre.SelectedRows.Count == 0) return;
            panelIgra.Visible = true;
            PostaviDostupnostPolja(false);
            PopuniPoljaIzTabele();
            btnPotvrdi.Text = "Potvrdi brisanje";
            btnPotvrdi.BackColor = Color.Tomato;
        }

        private void PostaviDostupnostPolja(bool dozvoljeno)
        {
            txtNaziv.ReadOnly = !dozvoljeno;
            txtKategorija.ReadOnly = !dozvoljeno;
            checkEkspanzija.Enabled = dozvoljeno;
            cmbOsnovnaIgra.Enabled = dozvoljeno && checkEkspanzija.Checked;
        }

        private void PopuniPoljaIzTabele()
        {
            if (dgvIgre.SelectedRows.Count == 0) return;

            var red = dgvIgre.SelectedRows[0];
            selektovanId = (int)red.Cells["Id"].Value;
            txtNaziv.Text = red.Cells["Naziv"].Value.ToString();
            txtKategorija.Text = red.Cells["Kategorija"].Value.ToString();

            string osnovnaIgraIzTabele = red.Cells["Ekspanzija/Osnovna Igra"].Value.ToString();

            if (osnovnaIgraIzTabele == "Osnovna igra")
            {
                checkEkspanzija.Checked = false;
                cmbOsnovnaIgra.SelectedIndex = -1;
            }
            else
            {
                checkEkspanzija.Checked = true;

                bool pronadjeno = false;
                for (int i = 0; i < cmbOsnovnaIgra.Items.Count; i++)
                {
                    Igra igraIzListe = (Igra)cmbOsnovnaIgra.Items[i];
                    if (igraIzListe.Naziv == osnovnaIgraIzTabele)
                    {
                        cmbOsnovnaIgra.SelectedIndex = i;
                        pronadjeno = true;
                        break;
                    }
                }

                if (!pronadjeno) cmbOsnovnaIgra.SelectedIndex = -1;
            }
        }

        private void checkEkspanzija_CheckedChanged(object sender, EventArgs e)
        {
            if (btnPotvrdi.Text == "Sačuvaj izmene")
                cmbOsnovnaIgra.Enabled = checkEkspanzija.Checked;
        }

        private void btnPotvrdi_Click(object sender, EventArgs e)
        {
            try
            {
                if (btnPotvrdi.Text == "Potvrdi brisanje")
                {
                    DialogResult dr = MessageBox.Show("Da li ste sigurni?", "Potvrda", MessageBoxButtons.YesNo);
                    if (dr == DialogResult.Yes)
                    {
                        Broker.Instance.ObrisiIgru(selektovanId);
                        MessageBox.Show("Igra uspešno obrisana!");
                    }
                    else return;
                }
                else
                {
                    Igra i = new Igra
                    {
                        Id = selektovanId,
                        Naziv = txtNaziv.Text,
                        Kategorija = txtKategorija.Text,
                        OsnovnaIgra = checkEkspanzija.Checked ? (Igra)cmbOsnovnaIgra.SelectedItem : null
                    };
                    Broker.Instance.IzmeniIgru(i);
                    MessageBox.Show("Izmene sačuvane!");
                }

                panelIgra.Visible = false;
                OsveziSvePodatke();
            }
            catch (Exception ex)
            {

                if (ex.InnerException is SqlException sqlEx && sqlEx.Number == 547 || ex.Message.Contains("547"))
                {
                    MessageBox.Show("Nije moguće obrisati ovu igru jer za nju postoje vezane ekspanzije. Prvo obrišite ekspanzije pa tek onda osnovnu igru.",
                                    "Zabrana brisanja", MessageBoxButtons.OK, MessageBoxIcon.Stop);
                }
                else
                {
                    MessageBox.Show("Ova igra ne može biti obrisana, jer postoje ekspanzije za nju: " + ex.Message);
                }
            }
        }

        private void UpravljajIgrom_Load(object sender, EventArgs e)
        {

        }
    }
}