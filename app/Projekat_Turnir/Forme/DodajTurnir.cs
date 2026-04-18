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
    public partial class DodajTurnir : Form
    {
        private BindingList<Partija> partijeZaUnos = new BindingList<Partija>();

        public DodajTurnir()
        {
            InitializeComponent();
        }

        private void DodajTurnir_Load(object sender, EventArgs e)
        {
            try
            {
                numNagradniFond.Maximum = 10000000;
                numNagradniFond.Minimum = 0;

                numPoeniIgraca1.Minimum = 0; 
                numPoeniIgraca1.Maximum = 1000;

                numPoeniIgraca2.Minimum = 0; 
                numPoeniIgraca2.Maximum = 1000;

                numTrajanje.Minimum = 0;
                numTrajanje.Maximum = 1000;

                dgvPartije.DataSource = partijeZaUnos;
                dgvPartije.CellFormatting += dgvPartije_CellFormatting;
                SrediTabelu();

                cmbIgra.DataSource = Broker.Instance.VratiSveIgre();

                List<Igrac> igraci = Broker.Instance.VratiSveIgrace();
                cmbIgrac1.DataSource = new List<Igrac>(igraci);
                cmbIgrac2.DataSource = new List<Igrac>(igraci);

                List<Moderator> sviModeratori = Broker.Instance.VratiSveModeratore();
                cmbModerator.DataSource = sviModeratori;

                if (Sesija.UlogovaniKorisnik != null && Sesija.UlogovaniKorisnik.Uloga == Uloga.Moderator)
                {
                    Moderator m = sviModeratori.FirstOrDefault(x => x.Clan.Id == Sesija.UlogovaniKorisnik.Clan.Id);

                    if (m != null)
                    {
                        cmbModerator.SelectedItem = m;
                        cmbModerator.Enabled = false;
                    }
                }
                else
                {
                    cmbModerator.SelectedIndex = -1;
                    cmbModerator.Enabled = true;
                }

                cmbIgrac1.SelectedIndex = -1;
                cmbIgrac2.SelectedIndex = -1;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Greška pri učitavanju resursa: " + ex.Message);
            }
        }

        private void SrediTabelu()
        {
            if (dgvPartije.Columns.Count > 0)
            {
                dgvPartije.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.None;

                if (dgvPartije.Columns.Contains("Turnir")) dgvPartije.Columns["Turnir"].Visible = false;

                dgvPartije.Columns["RedniBroj"].HeaderText = "Redni broj";
                dgvPartije.Columns["Igrac1"].HeaderText = "Igrač 1";
                dgvPartije.Columns["PoeniIgrac1"].HeaderText = "Poeni igrača 1";
                dgvPartije.Columns["Igrac2"].HeaderText = "Igrač 2";
                dgvPartije.Columns["PoeniIgrac2"].HeaderText = "Poeni igrača 2";
                dgvPartije.Columns["Trajanje"].HeaderText = "Trajanje (min)";

                foreach (DataGridViewColumn col in dgvPartije.Columns)
                {
                    col.AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
                }

                dgvPartije.Columns["RedniBroj"].FillWeight = 50;
                dgvPartije.Columns["Igrac1"].FillWeight = 150;
                dgvPartije.Columns["PoeniIgrac1"].FillWeight = 80;
                dgvPartije.Columns["Igrac2"].FillWeight = 150;
                dgvPartije.Columns["PoeniIgrac2"].FillWeight = 80;
                dgvPartije.Columns["Trajanje"].FillWeight = 80;

                dgvPartije.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            }
        }

        private void btnDodajPartiju_Click(object sender, EventArgs e)
        {
            if (cmbIgrac1.SelectedItem == null || cmbIgrac2.SelectedItem == null)
            {
                MessageBox.Show("Morate izabrati oba igrača za partiju!");
                return;
            }

            Igrac i1 = (Igrac)cmbIgrac1.SelectedItem;
            Igrac i2 = (Igrac)cmbIgrac2.SelectedItem;

            if (i1.Clan.Id == i2.Clan.Id)
            {
                MessageBox.Show("Ne možete izabrati istog igrača na obe pozicije!");
                return;
            }

            if (numPoeniIgraca1.Value < 0 || numPoeniIgraca2.Value < 0)
            {
                MessageBox.Show("Poeni ne mogu biti negativni!");
                return;
            }

            if (numTrajanje.Value <= 0)
            {
                MessageBox.Show("Trajanje partije mora biti veće od 0!");
                return;
            }

            Partija p = new Partija
            {
                RedniBroj = partijeZaUnos.Count + 1,
                Igrac1 = i1,
                Igrac2 = i2,
                PoeniIgrac1 = numPoeniIgraca1.Value,
                PoeniIgrac2 = numPoeniIgraca2.Value,
                Trajanje = numTrajanje.Value
            };

            partijeZaUnos.Add(p);
            if (partijeZaUnos.Count > 0)
            {
                cmbIgrac1.Enabled = false;
                cmbIgrac2.Enabled = false;
            }
            ResetujPoljaZaPartiju();
        }

        private void ResetujPoljaZaPartiju()
        {
            if (partijeZaUnos.Count == 0)
            {
                cmbIgrac1.Enabled = true;
                cmbIgrac2.Enabled = true;
                cmbIgrac1.SelectedIndex = -1;
                cmbIgrac2.SelectedIndex = -1;
            }
            else
            {
                cmbIgrac1.Enabled = false;
                cmbIgrac2.Enabled = false;
            }

            numPoeniIgraca1.Value = 0;
            numPoeniIgraca2.Value = 0;
            numTrajanje.Value = 0;
        }

        private void btnDodajTurnir_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(txtNaziv.Text))
                {
                    MessageBox.Show("Morate uneti naziv turnira.");
                    txtNaziv.Focus();
                    return;
                }

                if (cmbIgra.SelectedItem == null)
                {
                    MessageBox.Show("Morate izabrati igru.");
                    return;
                }

                if (numNagradniFond.Value <= 0)
                {
                    MessageBox.Show("Nagradni fond mora biti veći od 0.");
                    return;
                }

                if (cmbModerator.SelectedItem == null)
                {
                    MessageBox.Show("Morate izabrati moderatora koji vodi turnir.");
                    return;
                }

                if (partijeZaUnos.Count == 0)
                {
                    MessageBox.Show("Niste uneli nijednu partiju u tabelu. Dodajte barem jednu partiju pre čuvanja turnira.");
                    return;
                }

                Turnir t = new Turnir
                {
                    Naziv = txtNaziv.Text.Trim(),
                    Igra = (Igra)cmbIgra.SelectedItem,
                    DatumOdrzavanja = dtpDatum.Value,
                    NagradniFond = numNagradniFond.Value,
                    Moderator = (Moderator)cmbModerator.SelectedItem,
                    ListaPartija = partijeZaUnos.ToList()
                };

                Broker.Instance.SacuvajKompletanTurnir(t);
                MessageBox.Show("Turnir i sve partije su uspešno sačuvani!");
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Sistemska greška pri čuvanju: " + ex.Message);
            }
        }

        private void dgvPartije_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0) return;

            if (dgvPartije.Rows[e.RowIndex].DataBoundItem is Partija p)
            {
                string colName = dgvPartije.Columns[e.ColumnIndex].Name;

                if (colName == "Igrac1" && p.Igrac1 != null)
                {
                    e.Value = p.Igrac1.Clan.Ime + " " + p.Igrac1.Clan.Prezime;
                    e.FormattingApplied = true;
                }
                else if (colName == "Igrac2" && p.Igrac2 != null)
                {
                    e.Value = p.Igrac2.Clan.Ime + " " + p.Igrac2.Clan.Prezime;
                    e.FormattingApplied = true;
                }
            }
        }

        private void btnObrisiPartiju_Click(object sender, EventArgs e)
        {
            if (dgvPartije.SelectedRows.Count > 0)
            {
                Partija p = (Partija)dgvPartije.SelectedRows[0].DataBoundItem;
                partijeZaUnos.Remove(p);

                for (int i = 0; i < partijeZaUnos.Count; i++)
                {
                    partijeZaUnos[i].RedniBroj = i + 1;
                }

                if (partijeZaUnos.Count == 0)
                {
                    cmbIgrac1.Enabled = true;
                    cmbIgrac2.Enabled = true;
                }

                dgvPartije.Refresh();
            }
            else
            {
                MessageBox.Show("Molimo vas, izaberite partiju koju želite da obrišete.");
            }
        }
    }
}