using BrokerBazePodataka;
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
    public partial class StatistikaIgraca : Form
    {
        public StatistikaIgraca()
        {
            InitializeComponent();
        }

        private void StatistikaIgraca_Load(object sender, EventArgs e)
        {

            try
            {
                int idClana = Sesija.UlogovaniKorisnik.Clan.Id;

                var stat = Broker.Instance.VratiStatistikuIgraca(idClana);

                lblNaslov.Text = $"Statistika za: {Sesija.UlogovaniKorisnik.Clan.Ime} {Sesija.UlogovaniKorisnik.Clan.Prezime}";

                lblBrojTurnira.Text = stat.brTurnira.ToString() + " turnira";
                lblPoeni.Text = stat.poeni.ToString("N2");
                lblPobede.Text = stat.pobede.ToString();
                lblProcenat.Text = stat.procenat.ToString("N1") + " %";

                if (stat.procenat > 50) lblProcenat.ForeColor = Color.Green;
                else if (stat.procenat > 0) lblProcenat.ForeColor = Color.Orange;
                else lblProcenat.ForeColor = Color.Gray;
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

    }
}
