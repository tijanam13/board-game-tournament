using Domen;
using BrokerBazePodataka;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Windows.Forms;
using System.Linq;

namespace Forme
{
    public partial class PrikazClanova : Form
    {
        private BindingList<AdminPrikaz> admini;
        private BindingList<ModeratorPrikaz> moderatori;
        private BindingList<IgracPrikaz> igraci;

        private bool isClearing = false;

        public PrikazClanova()
        {
            InitializeComponent();
        }

        private void PrikazClanova_Load(object sender, EventArgs e)
        {
            OsveziSveTabele();

            if (Sesija.UlogovaniKorisnik != null)
            {
                Uloga uloga = Sesija.UlogovaniKorisnik.Uloga;

                if (uloga == Uloga.Igrac || uloga == Uloga.Moderator)
                {
                    btnUpravljaj.Visible = false;
                }
            }
        }

        public void OsveziSveTabele()
        {
            try
            {
                isClearing = true;

                admini = new BindingList<AdminPrikaz>(Broker.Instance.VratiAdmineZaPrikaz());
                moderatori = new BindingList<ModeratorPrikaz>(Broker.Instance.VratiModeratoreZaPrikaz());
                igraci = new BindingList<IgracPrikaz>(Broker.Instance.VratiIgraceZaPrikaz());

                dgvAdministratori.DataSource = admini;
                dgvModeratori.DataSource = moderatori;
                dgvIgraci.DataSource = igraci;

                SrediIzgledTabela();

                PonistiSelekcijuUsvimTabelama();

                isClearing = false;
            }
            catch (Exception ex)
            {
                isClearing = false;
                MessageBox.Show("Greška pri učitavanju: " + ex.Message);
            }
        }

        private void PonistiSelekcijuUsvimTabelama()
        {

            dgvAdministratori.ClearSelection();
            dgvAdministratori.CurrentCell = null;

            dgvModeratori.ClearSelection();
            dgvModeratori.CurrentCell = null;

            dgvIgraci.ClearSelection();
            dgvIgraci.CurrentCell = null;
        }

        private void SrediIzgledTabela()
        {
            FormatirajTabelu(dgvAdministratori);
            FormatirajTabelu(dgvModeratori);
            FormatirajTabelu(dgvIgraci);

            if (dgvAdministratori.Columns.Count > 0)
            {
                dgvAdministratori.Columns["Id"].Visible = false;
                dgvAdministratori.Columns["OriginalniObjekat"].Visible = false;
                if (dgvAdministratori.Columns.Contains("DatumUclanjenja"))
                    dgvAdministratori.Columns["DatumUclanjenja"].Visible = false;
            }

            if (dgvModeratori.Columns.Count > 0)
            {
                dgvModeratori.Columns["Id"].Visible = false;
                dgvModeratori.Columns["OriginalniObjekat"].Visible = false;
                if (dgvModeratori.Columns.Contains("DatumUclanjenja"))
                    dgvModeratori.Columns["DatumUclanjenja"].Visible = false;
            }

            if (dgvIgraci.Columns.Count > 0)
            {
                dgvIgraci.Columns["Id"].Visible = false;
                dgvIgraci.Columns["OriginalniObjekat"].Visible = false;

                if (dgvIgraci.Columns.Contains("DatumUclanjenja"))
                {
                    dgvIgraci.Columns["DatumUclanjenja"].Visible = false;
                }
            }
        }

        private void FormatirajTabelu(DataGridView dgv)
        {
            dgv.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            dgv.MultiSelect = false;
            dgv.ReadOnly = true;
            dgv.AllowUserToAddRows = false;
            dgv.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        }


        private void dgvAdministratori_SelectionChanged(object sender, EventArgs e)
        {
            if (isClearing) return;
            if (dgvAdministratori.SelectedRows.Count > 0)
            {
                isClearing = true;
                dgvModeratori.ClearSelection();
                dgvModeratori.CurrentCell = null;
                dgvIgraci.ClearSelection();
                dgvIgraci.CurrentCell = null;
                isClearing = false;
            }
        }

        private void dgvModeratori_SelectionChanged(object sender, EventArgs e)
        {
            if (isClearing) return;
            if (dgvModeratori.SelectedRows.Count > 0)
            {
                isClearing = true;
                dgvAdministratori.ClearSelection();
                dgvAdministratori.CurrentCell = null;
                dgvIgraci.ClearSelection();
                dgvIgraci.CurrentCell = null;
                isClearing = false;
            }
        }

        private void dgvIgraci_SelectionChanged(object sender, EventArgs e)
        {
            if (isClearing) return;
            if (dgvIgraci.SelectedRows.Count > 0)
            {
                isClearing = true;
                dgvAdministratori.ClearSelection();
                dgvAdministratori.CurrentCell = null;
                dgvModeratori.ClearSelection();
                dgvModeratori.CurrentCell = null;
                isClearing = false;
            }
        }

        private void btnUpravljaj_Click(object sender, EventArgs e)
        {


            Clan selektovaniClan = null;
            Uloga ulogaIzTabele = Uloga.Igrac;

            if (dgvIgraci.SelectedRows.Count > 0)
            {
                var p = (IgracPrikaz)dgvIgraci.SelectedRows[0].DataBoundItem;
                selektovaniClan = p.OriginalniObjekat.Clan;
                ulogaIzTabele = Uloga.Igrac;
            }
            else if (dgvModeratori.SelectedRows.Count > 0)
            {
                var p = (ModeratorPrikaz)dgvModeratori.SelectedRows[0].DataBoundItem;
                selektovaniClan = p.OriginalniObjekat.Clan;
                ulogaIzTabele = Uloga.Moderator;
            }
            else if (dgvAdministratori.SelectedRows.Count > 0)
            {
                var p = (AdminPrikaz)dgvAdministratori.SelectedRows[0].DataBoundItem;
                selektovaniClan = p.OriginalniObjekat.Clan;
                ulogaIzTabele = Uloga.Admin;
            }

            if (selektovaniClan != null)
            {
                Korisnik k = Broker.Instance.VratiKorisnikaPoClanu(selektovaniClan.Id);


                if (k == null)
                {
                    k = new Korisnik
                    {
                        Clan = selektovaniClan,
                        KorisnickoIme = "",
                        Lozinka = "",
                        Uloga = ulogaIzTabele
                    };
                }

                UpravljajClanom forma = new UpravljajClanom(k, this);
                forma.ShowDialog();
                OsveziSveTabele();
            }
            else
            {
                MessageBox.Show("Molimo vas, izaberite jednog člana iz bilo koje tabele.");
            }
        }
    }
}