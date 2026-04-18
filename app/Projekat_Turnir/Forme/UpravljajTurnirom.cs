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
    public partial class UpravljajTurnirom : Form
    {
        private Turnir selektovaniTurnir; 
        private PrikazTurnira roditeljskaForma;
        private BindingList<Partija> listaPartija;

        public UpravljajTurnirom(Turnir t, PrikazTurnira roditelj)
        {
            InitializeComponent();
            this.selektovaniTurnir = t;
            this.roditeljskaForma = roditelj;
            dgvPartije.CellFormatting += dgvPartije_CellFormatting;
        }

        private void UpravljajTurnirom_Load(object sender, EventArgs e)
        {
            try
            {
                numNagradniFond.Maximum = 10000000;
                numPoeniIgraca1.Minimum = 0;
                numPoeniIgraca2.Minimum = 0;
                numTrajanje.Minimum = 0;

                OsveziObjekatIzBaze();
                PostaviRezimRada("Pregled");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška: " + ex.Message);
            }
        }

        private void OsveziObjekatIzBaze()
        {
            selektovaniTurnir = Broker.Instance.VratiTurnirSaPartijama(selektovaniTurnir.Id);

            listaPartija = new BindingList<Partija>(new List<Partija>(selektovaniTurnir.ListaPartija));
            dgvPartije.DataSource = listaPartija;
            SrediTabelu();

            cmbIgra.DataSource = Broker.Instance.VratiSveIgre();
            List<Igrac> igraci = Broker.Instance.VratiSveIgrace();
            cmbIgrac1.DataSource = new List<Igrac>(igraci);
            cmbIgrac2.DataSource = new List<Igrac>(igraci);
            cmbModerator.DataSource = Broker.Instance.VratiSveModeratore();

            PopuniPoljaIzObjekta();
        }

        private void PopuniPoljaIzObjekta()
        {
            txtNaziv.Text = selektovaniTurnir.Naziv;
            numNagradniFond.Value = selektovaniTurnir.NagradniFond;
            dtpDatum.Value = selektovaniTurnir.DatumOdrzavanja;

            cmbIgra.SelectedIndex = ((List<Igra>)cmbIgra.DataSource).FindIndex(x => x.Id == selektovaniTurnir.Igra.Id);
            cmbModerator.SelectedIndex = ((List<Moderator>)cmbModerator.DataSource).FindIndex(x => x.Clan.Id == selektovaniTurnir.Moderator.Clan.Id);

            listaPartija.Clear();
            foreach (var p in selektovaniTurnir.ListaPartija)
            {
                listaPartija.Add(p);
            }

            if (listaPartija.Count > 0)
            {
                Partija prva = listaPartija[0];
                cmbIgrac1.SelectedIndex = ((List<Igrac>)cmbIgrac1.DataSource).FindIndex(x => x.Clan.Id == prva.Igrac1.Clan.Id);
                cmbIgrac2.SelectedIndex = ((List<Igrac>)cmbIgrac2.DataSource).FindIndex(x => x.Clan.Id == prva.Igrac2.Clan.Id);
            }
        }

        private void PostaviRezimRada(string rezim)
        {
            bool admin = Sesija.UlogovaniKorisnik.Uloga == Uloga.Admin;

            switch (rezim)
            {
                case "Pregled":
                    PostaviKontrole(false);
                    btnIzmeniTurnir.Enabled = true;
                    btnObrisiTurnir.Enabled = admin;
                    btnSacuvajPromene.Enabled = false;
                    btnPotvrdiBrisanje.Enabled = false;
                    break;

                case "Izmena":
                    PostaviKontrole(true);
                    btnIzmeniTurnir.Enabled = false;
                    btnObrisiTurnir.Enabled = admin;
                    btnSacuvajPromene.Enabled = true;
                    btnPotvrdiBrisanje.Enabled = false;
                    break;

                case "Brisanje":
                    PopuniPoljaIzObjekta();
                    PostaviKontrole(false);
                    btnIzmeniTurnir.Enabled = true; 
                    btnObrisiTurnir.Enabled = false;
                    btnSacuvajPromene.Enabled = false;
                    btnPotvrdiBrisanje.Enabled = true;
                    break;
            }
        }

        private void PostaviKontrole(bool editabilno)
        {
            txtNaziv.Enabled = editabilno;
            numNagradniFond.Enabled = editabilno;
            dtpDatum.Enabled = editabilno;
            cmbIgra.Enabled = editabilno;
            cmbModerator.Enabled = editabilno;
            gbPartija.Enabled = editabilno;
            btnDodajPartiju.Enabled = editabilno;
            btnObrisiPartiju.Enabled = editabilno;

            if (editabilno)
            {
                bool imaPartija = listaPartija.Count > 0;
                cmbIgrac1.Enabled = !imaPartija;
                cmbIgrac2.Enabled = !imaPartija;
            }
            else
            {
                cmbIgrac1.Enabled = false;
                cmbIgrac2.Enabled = false;
            }
        }

        private void btnIzmeniTurnir_Click(object sender, EventArgs e)
        {
            PostaviRezimRada("Izmena");
        }

        private void btnObrisiTurnir_Click(object sender, EventArgs e)
        {
            PostaviRezimRada("Brisanje");
        }

        private void btnDodajPartiju_Click(object sender, EventArgs e)
        {
            if (cmbIgrac1.SelectedItem == null || cmbIgrac2.SelectedItem == null) return;

            Igrac i1 = (Igrac)cmbIgrac1.SelectedItem;
            Igrac i2 = (Igrac)cmbIgrac2.SelectedItem;

            if (i1.Clan.Id == i2.Clan.Id)
            {
                MessageBox.Show("Igrači moraju biti različiti!");
                return;
            }

            if (numTrajanje.Value <= 0)
            {
                MessageBox.Show("Trajanje mora biti veće od 0!");
                return;
            }

            listaPartija.Add(new Partija
            {
                RedniBroj = listaPartija.Count + 1,
                Igrac1 = i1,
                Igrac2 = i2,
                PoeniIgrac1 = numPoeniIgraca1.Value, 
                PoeniIgrac2 = numPoeniIgraca2.Value, 
                Trajanje = numTrajanje.Value
            });

            cmbIgrac1.Enabled = false;
            cmbIgrac2.Enabled = false;

            ResetujPoljaZaPartiju();
        }

        private void btnObrisiPartiju_Click(object sender, EventArgs e)
        {
            if (dgvPartije.SelectedRows.Count > 0)
            {
                Partija p = (Partija)dgvPartije.SelectedRows[0].DataBoundItem;
                listaPartija.Remove(p);

                for (int i = 0; i < listaPartija.Count; i++) listaPartija[i].RedniBroj = i + 1;

                if (listaPartija.Count == 0)
                {
                    cmbIgrac1.Enabled = true;
                    cmbIgrac2.Enabled = true;
                }
                dgvPartije.Refresh();
            }
        }

        private void btnSacuvajPromene_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtNaziv.Text) || listaPartija.Count == 0)
            {
                MessageBox.Show("Unesite naziv i bar jednu partiju!");
                return;
            }

            try
            {
                selektovaniTurnir.Naziv = txtNaziv.Text;
                selektovaniTurnir.NagradniFond = numNagradniFond.Value;
                selektovaniTurnir.DatumOdrzavanja = dtpDatum.Value;
                selektovaniTurnir.Igra = (Igra)cmbIgra.SelectedItem;
                selektovaniTurnir.Moderator = (Moderator)cmbModerator.SelectedItem;
                selektovaniTurnir.ListaPartija = listaPartija.ToList();

                Broker.Instance.IzmeniKompletanTurnir(selektovaniTurnir);
                MessageBox.Show("Izmene su uspešno sačuvane!");

                OsveziObjekatIzBaze();
                PostaviRezimRada("Pregled");
                roditeljskaForma.OsveziPodatke();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška: " + ex.Message);
            }
        }

        private void btnPotvrdiBrisanje_Click(object sender, EventArgs e)
        {
            DialogResult dr = MessageBox.Show($"Da li ste sigurni da želite da obrišete turnir '{selektovaniTurnir.Naziv}'?", "Potvrda brisanja", MessageBoxButtons.YesNo, MessageBoxIcon.Warning);
            if (dr == DialogResult.Yes)
            {
                try
                {
                    Broker.Instance.ObrisiTurnir(selektovaniTurnir.Id);
                    MessageBox.Show("Turnir je uspešno obrisan.");
                    roditeljskaForma.OsveziPodatke();
                    this.Close();
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Greška pri brisanju: " + ex.Message);
                }
            }
        }

        private void ResetujPoljaZaPartiju()
        {
            numPoeniIgraca1.Value = 0;
            numPoeniIgraca2.Value = 0;
            numTrajanje.Value = 0;
        }

        private void SrediTabelu()
        {
            if (dgvPartije.Columns.Count > 0)
            {
                if (dgvPartije.Columns.Contains("Turnir")) dgvPartije.Columns["Turnir"].Visible = false;
                if (dgvPartije.Columns.Contains("TurnirID")) dgvPartije.Columns["TurnirID"].Visible = false;
                dgvPartije.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
                dgvPartije.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            }
        }

        private void dgvPartije_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0) return;
            if (dgvPartije.Rows[e.RowIndex].DataBoundItem is Partija p)
            {
                string colName = dgvPartije.Columns[e.ColumnIndex].Name;
                if (colName == "Igrac1" && p.Igrac1 != null) e.Value = p.Igrac1.Clan.Ime + " " + p.Igrac1.Clan.Prezime;
                if (colName == "Igrac2" && p.Igrac2 != null) e.Value = p.Igrac2.Clan.Ime + " " + p.Igrac2.Clan.Prezime;
            }
        }
    }
}