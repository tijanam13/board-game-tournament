using BrokerBazePodataka;
using Domen;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Linq;
using System.Windows.Forms;

namespace Forme
{
    public partial class PrikazDetaljaUcesca : Form
    {
        private Turnir selektovaniTurnir;

        public PrikazDetaljaUcesca(Turnir t)
        {
            InitializeComponent();
            this.selektovaniTurnir = t;
        }

        private void PrikazDetaljaUcesca_Load(object sender, EventArgs e)
        {
            dgvPartije.CellFormatting += dgvPartije_CellFormatting;

            try
            {
                selektovaniTurnir = Broker.Instance.VratiTurnirSaPartijama(selektovaniTurnir.Id);

                if (selektovaniTurnir != null)
                {
                    InicijalizujPomocnePodatke();

                    PopuniPolja();

                    dgvPartije.DataSource = new BindingList<Partija>(selektovaniTurnir.ListaPartija);
                    SrediIzgledTabele();

                    ZakljucajFormu();
                }
                else
                {
                    MessageBox.Show("Greška: Turnir nije pronađen u bazi.");
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Sistemska greška: " + ex.Message);
            }
        }

        private void InicijalizujPomocnePodatke()
        {
            cmbIgra.DataSource = Broker.Instance.VratiSveIgre();
            cmbModerator.DataSource = Broker.Instance.VratiSveModeratore();
        }
        private void PopuniPolja()
        {
            txtNaziv.Text = selektovaniTurnir.Naziv;

            numNagradniFond.Maximum = 100000000;
            numNagradniFond.DecimalPlaces = 2;

            numNagradniFond.Value = (decimal)selektovaniTurnir.NagradniFond;

            dtpDatum.Value = selektovaniTurnir.DatumOdrzavanja;

            if (cmbIgra.DataSource != null)
                cmbIgra.SelectedIndex = ((List<Igra>)cmbIgra.DataSource).FindIndex(x => x.Id == selektovaniTurnir.Igra.Id);

            if (cmbModerator.DataSource != null)
                cmbModerator.SelectedIndex = ((List<Moderator>)cmbModerator.DataSource).FindIndex(x => x.Clan.Id == selektovaniTurnir.Moderator.Clan.Id);
        }

        private void ZakljucajFormu()
        {
            txtNaziv.ReadOnly = true;

            numNagradniFond.Enabled = false;

            dtpDatum.Enabled = false;
            cmbIgra.Enabled = false;
            cmbModerator.Enabled = false;

            dgvPartije.ReadOnly = true;
            dgvPartije.AllowUserToAddRows = false;
            dgvPartije.AllowUserToDeleteRows = false;
            dgvPartije.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        }

        private void SrediIzgledTabele()
        {
            if (dgvPartije.Columns.Count > 0)
            {
                dgvPartije.Columns["RedniBroj"].HeaderText = "Redni broj";
                dgvPartije.Columns["RedniBroj"].DisplayIndex = 0;

                dgvPartije.Columns["Trajanje"].HeaderText = "Trajanje";
                dgvPartije.Columns["Trajanje"].DisplayIndex = 1;

                dgvPartije.Columns["Igrac1"].HeaderText = "Igrač 1";
                dgvPartije.Columns["Igrac1"].DisplayIndex = 2;

                dgvPartije.Columns["PoeniIgrac1"].HeaderText = "Poeni igrača 1";
                dgvPartije.Columns["PoeniIgrac1"].DisplayIndex = 3;

                dgvPartije.Columns["Igrac2"].HeaderText = "Igrač 2";
                dgvPartije.Columns["Igrac2"].DisplayIndex = 4;

                dgvPartije.Columns["PoeniIgrac2"].HeaderText = "Poeni igrača 2";
                dgvPartije.Columns["PoeniIgrac2"].DisplayIndex = 5;

                if (dgvPartije.Columns.Contains("Turnir"))
                    dgvPartije.Columns["Turnir"].Visible = false;

                dgvPartije.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            }
        }
        private void dgvPartije_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0) return;

            if (dgvPartije.Columns[e.ColumnIndex].Name == "Igrac1" || dgvPartije.Columns[e.ColumnIndex].Name == "Igrac2")
            {
                if (e.Value is Igrac igrac)
                {
                    e.Value = $"{igrac.Clan.Ime} {igrac.Clan.Prezime}";
                    e.FormattingApplied = true;
                }
            }
        }
    }
}