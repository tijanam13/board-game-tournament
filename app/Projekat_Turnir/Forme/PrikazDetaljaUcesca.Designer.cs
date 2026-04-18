namespace Forme
{
    partial class PrikazDetaljaUcesca
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            dtpDatum = new DateTimePicker();
            numNagradniFond = new NumericUpDown();
            cmbIgra = new ComboBox();
            label11 = new Label();
            cmbModerator = new ComboBox();
            txtNaziv = new TextBox();
            label4 = new Label();
            label3 = new Label();
            label1 = new Label();
            panel1 = new Panel();
            label2 = new Label();
            dgvPartije = new DataGridView();
            label5 = new Label();
            ((System.ComponentModel.ISupportInitialize)numNagradniFond).BeginInit();
            panel1.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)dgvPartije).BeginInit();
            SuspendLayout();
            // 
            // dtpDatum
            // 
            dtpDatum.Location = new Point(21, 140);
            dtpDatum.Name = "dtpDatum";
            dtpDatum.Size = new Size(221, 27);
            dtpDatum.TabIndex = 6;
            // 
            // numNagradniFond
            // 
            numNagradniFond.DecimalPlaces = 2;
            numNagradniFond.Location = new Point(21, 88);
            numNagradniFond.Name = "numNagradniFond";
            numNagradniFond.Size = new Size(221, 27);
            numNagradniFond.TabIndex = 17;
            // 
            // cmbIgra
            // 
            cmbIgra.FormattingEnabled = true;
            cmbIgra.Location = new Point(278, 142);
            cmbIgra.Name = "cmbIgra";
            cmbIgra.Size = new Size(455, 28);
            cmbIgra.TabIndex = 10;
            // 
            // label11
            // 
            label11.AutoSize = true;
            label11.Location = new Point(278, 119);
            label11.Name = "label11";
            label11.Size = new Size(35, 20);
            label11.TabIndex = 9;
            label11.Text = "Igra";
            // 
            // cmbModerator
            // 
            cmbModerator.FormattingEnabled = true;
            cmbModerator.Location = new Point(278, 87);
            cmbModerator.Name = "cmbModerator";
            cmbModerator.Size = new Size(455, 28);
            cmbModerator.TabIndex = 7;
            // 
            // txtNaziv
            // 
            txtNaziv.Location = new Point(21, 33);
            txtNaziv.Name = "txtNaziv";
            txtNaziv.Size = new Size(712, 27);
            txtNaziv.TabIndex = 1;
            // 
            // label4
            // 
            label4.AutoSize = true;
            label4.Location = new Point(278, 64);
            label4.Name = "label4";
            label4.Size = new Size(80, 20);
            label4.TabIndex = 3;
            label4.Text = "Moderator";
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(21, 119);
            label3.Name = "label3";
            label3.Size = new Size(131, 20);
            label3.TabIndex = 2;
            label3.Text = "Datum održavanja";
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(21, 10);
            label1.Name = "label1";
            label1.Size = new Size(46, 20);
            label1.TabIndex = 0;
            label1.Text = "Naziv";
            // 
            // panel1
            // 
            panel1.Controls.Add(dtpDatum);
            panel1.Controls.Add(numNagradniFond);
            panel1.Controls.Add(cmbIgra);
            panel1.Controls.Add(label11);
            panel1.Controls.Add(cmbModerator);
            panel1.Controls.Add(txtNaziv);
            panel1.Controls.Add(label4);
            panel1.Controls.Add(label3);
            panel1.Controls.Add(label2);
            panel1.Controls.Add(label1);
            panel1.Location = new Point(15, 14);
            panel1.Name = "panel1";
            panel1.Size = new Size(773, 189);
            panel1.TabIndex = 14;
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(21, 65);
            label2.Name = "label2";
            label2.Size = new Size(106, 20);
            label2.TabIndex = 1;
            label2.Text = "Nagradni fond";
            // 
            // dgvPartije
            // 
            dgvPartije.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvPartije.Location = new Point(15, 256);
            dgvPartije.Name = "dgvPartije";
            dgvPartije.RowHeadersWidth = 51;
            dgvPartije.Size = new Size(1318, 239);
            dgvPartije.TabIndex = 15;
            // 
            // label5
            // 
            label5.AutoSize = true;
            label5.Location = new Point(15, 224);
            label5.Name = "label5";
            label5.Size = new Size(50, 20);
            label5.TabIndex = 16;
            label5.Text = "Partije";
            // 
            // PrikazDetaljaUcesca
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1345, 525);
            Controls.Add(label5);
            Controls.Add(panel1);
            Controls.Add(dgvPartije);
            Name = "PrikazDetaljaUcesca";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "PrikazDetaljaUcesca";
            Load += PrikazDetaljaUcesca_Load;
            ((System.ComponentModel.ISupportInitialize)numNagradniFond).EndInit();
            panel1.ResumeLayout(false);
            panel1.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)dgvPartije).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private DateTimePicker dtpDatum;
        private NumericUpDown numNagradniFond;
        private ComboBox cmbIgra;
        private Label label11;
        private ComboBox cmbModerator;
        private TextBox txtNaziv;
        private Label label4;
        private Label label3;
        private Label label1;
        private Panel panel1;
        private Label label2;
        private DataGridView dgvPartije;
        private Label label5;
    }
}