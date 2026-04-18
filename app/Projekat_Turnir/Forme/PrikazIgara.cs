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
    public partial class PrikazIgara : Form
    {
        public PrikazIgara()
        {
            InitializeComponent();
        }

        private void PrikazIgara_Load(object sender, EventArgs e)
        {
            UcitajIgre();
        }

        private void UcitajIgre()
        {
            try
            {
                dgvIgre.DataSource = Broker.Instance.VratiSveIgreZaPrikaz();


                if (dgvIgre.Columns.Contains("Ekspanzija/Osnovna Igra"))
                {
                    dgvIgre.Columns["Ekspanzija/Osnovna Igra"].HeaderText = "Ekspanzija / Osnovna igra";
                }

                dgvIgre.Columns["Naziv"].HeaderText = "Naziv igre";
                dgvIgre.Columns["Kategorija"].HeaderText = "Kategorija";



            }
            catch (Exception ex)
            {
                MessageBox.Show("Sistemska greška pri prikazu: " + ex.Message);
            }
        }


    }
}

