using Domen;
using BrokerBazePodataka;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;

namespace Forme
{
    public partial class PrikazTurnira : Form
    {
        private List<Turnir> sviTurniri;

        public PrikazTurnira()
        {
            InitializeComponent();
            dgvTurniri.CellFormatting += dgvTurniri_CellFormatting;

        }

        private void PrikazTurnira_Load(object sender, EventArgs e)
        {
            dgvTurniri.AutoGenerateColumns = false;
            PodesiKolone();
            OsveziPodatke();
            if (Sesija.UlogovaniKorisnik != null && Sesija.UlogovaniKorisnik.Uloga == Uloga.Igrac)
            {

                btnUpravljaj.Visible = false;
            }
        }

        private void PodesiKolone()
        {
            dgvTurniri.Columns.Clear();

            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Id", HeaderText = "ID", Name = "Id", Visible = false });
            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Naziv", HeaderText = "Naziv Turnira", Name = "Naziv" });
            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "DatumOdrzavanja", HeaderText = "Datum Održavanja", Name = "Datum" });
            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "NagradniFond", HeaderText = "Nagradni Fond", Name = "Nagrada" });
            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { Name = "Igra", HeaderText = "Igra" });
            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { Name = "Moderator", HeaderText = "Moderator" });
            dgvTurniri.Columns.Add(new DataGridViewTextBoxColumn { Name = "Sertifikat", HeaderText = "Br. Sertifikata" });


            dgvTurniri.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;

            dgvTurniri.Columns["Naziv"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
            dgvTurniri.Columns["Naziv"].MinimumWidth = 150;

            dgvTurniri.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            dgvTurniri.MultiSelect = false;
            dgvTurniri.ReadOnly = true;
        }

        public void OsveziPodatke()
        {
            try
            {
                sviTurniri = Broker.Instance.VratiSveTurnire();
                dgvTurniri.DataSource = new BindingList<Turnir>(sviTurniri);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška pri učitavanju turnira: " + ex.Message);
            }
        }

        private void dgvTurniri_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0) return;

            if (dgvTurniri.Rows[e.RowIndex].DataBoundItem is Turnir t)
            {
                string kolona = dgvTurniri.Columns[e.ColumnIndex].Name;

                if (kolona == "Igra" && t.Igra != null)
                {
                    e.Value = t.Igra.Naziv;
                }
                else if (kolona == "Moderator" && t.Moderator != null)
                {
                    e.Value = t.Moderator.Clan.Ime + " " + t.Moderator.Clan.Prezime;
                }
                else if (kolona == "Sertifikat" && t.Moderator != null)
                {
                    e.Value = t.Moderator.BrojSertifikata;
                }
                else if (kolona == "Datum" && e.Value is DateTime dt)
                {
                    e.Value = dt.ToString("dd.MM.yyyy.");
                }
            }
        }

        private void btnUpravljaj_Click_1(object sender, EventArgs e)
        {
            if (dgvTurniri.SelectedRows.Count > 0)
            {
                Turnir selektovaniTurnir = (Turnir)dgvTurniri.SelectedRows[0].DataBoundItem;
                UpravljajTurnirom formaDetalji = new UpravljajTurnirom(selektovaniTurnir, this);
                formaDetalji.ShowDialog();
            }
            else
            {
                MessageBox.Show("Molimo vas, izaberite turnir iz tabele.");
            }
        }

        private void txtPretraga_TextChanged(object sender, EventArgs e)
        {
            string filter = txtPretraga.Text.ToLower();
            if (string.IsNullOrWhiteSpace(filter))
            {
                dgvTurniri.DataSource = new BindingList<Turnir>(sviTurniri);
            }
            else
            {
                var filtrirani = sviTurniri.Where(t => t.Naziv.ToLower().Contains(filter)).ToList();
                dgvTurniri.DataSource = new BindingList<Turnir>(filtrirani);
            }
        }
    }
}