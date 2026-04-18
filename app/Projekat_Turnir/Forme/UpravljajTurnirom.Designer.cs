namespace Forme
{
    partial class UpravljajTurnirom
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
            btnIzmeniTurnir = new Button();
            numPoeniIgraca2 = new NumericUpDown();
            numPoeniIgraca1 = new NumericUpDown();
            numTrajanje = new NumericUpDown();
            label10 = new Label();
            cmbIgrac2 = new ComboBox();
            cmbIgrac1 = new ComboBox();
            label9 = new Label();
            label8 = new Label();
            label7 = new Label();
            label6 = new Label();
            btnDodajPartiju = new Button();
            label2 = new Label();
            gbPartija = new GroupBox();
            dtpDatum = new DateTimePicker();
            numNagradniFond = new NumericUpDown();
            cmbIgra = new ComboBox();
            label11 = new Label();
            cmbModerator = new ComboBox();
            txtNaziv = new TextBox();
            label4 = new Label();
            label3 = new Label();
            panel1 = new Panel();
            label1 = new Label();
            dgvPartije = new DataGridView();
            btnObrisiPartiju = new Button();
            btnObrisiTurnir = new Button();
            btnSacuvajPromene = new Button();
            btnPotvrdiBrisanje = new Button();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca2).BeginInit();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca1).BeginInit();
            ((System.ComponentModel.ISupportInitialize)numTrajanje).BeginInit();
            gbPartija.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)numNagradniFond).BeginInit();
            panel1.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)dgvPartije).BeginInit();
            SuspendLayout();
            // 
            // btnIzmeniTurnir
            // 
            btnIzmeniTurnir.Location = new Point(1034, 75);
            btnIzmeniTurnir.Name = "btnIzmeniTurnir";
            btnIzmeniTurnir.Size = new Size(149, 40);
            btnIzmeniTurnir.TabIndex = 10;
            btnIzmeniTurnir.Text = "Izmeni turnir";
            btnIzmeniTurnir.UseVisualStyleBackColor = true;
            btnIzmeniTurnir.Click += btnIzmeniTurnir_Click;
            // 
            // numPoeniIgraca2
            // 
            numPoeniIgraca2.DecimalPlaces = 2;
            numPoeniIgraca2.Location = new Point(128, 168);
            numPoeniIgraca2.Name = "numPoeniIgraca2";
            numPoeniIgraca2.Size = new Size(150, 27);
            numPoeniIgraca2.TabIndex = 16;
            // 
            // numPoeniIgraca1
            // 
            numPoeniIgraca1.DecimalPlaces = 2;
            numPoeniIgraca1.Location = new Point(128, 130);
            numPoeniIgraca1.Name = "numPoeniIgraca1";
            numPoeniIgraca1.Size = new Size(150, 27);
            numPoeniIgraca1.TabIndex = 15;
            // 
            // numTrajanje
            // 
            numTrajanje.DecimalPlaces = 2;
            numTrajanje.Location = new Point(127, 205);
            numTrajanje.Name = "numTrajanje";
            numTrajanje.Size = new Size(150, 27);
            numTrajanje.TabIndex = 9;
            // 
            // label10
            // 
            label10.AutoSize = true;
            label10.Location = new Point(14, 205);
            label10.Name = "label10";
            label10.Size = new Size(100, 20);
            label10.TabIndex = 14;
            label10.Text = "Trajanje (min)";
            // 
            // cmbIgrac2
            // 
            cmbIgrac2.FormattingEnabled = true;
            cmbIgrac2.Location = new Point(127, 91);
            cmbIgrac2.Name = "cmbIgrac2";
            cmbIgrac2.Size = new Size(292, 28);
            cmbIgrac2.TabIndex = 11;
            // 
            // cmbIgrac1
            // 
            cmbIgrac1.FormattingEnabled = true;
            cmbIgrac1.Location = new Point(127, 51);
            cmbIgrac1.Name = "cmbIgrac1";
            cmbIgrac1.Size = new Size(292, 28);
            cmbIgrac1.TabIndex = 10;
            // 
            // label9
            // 
            label9.AutoSize = true;
            label9.Location = new Point(14, 168);
            label9.Name = "label9";
            label9.Size = new Size(102, 20);
            label9.TabIndex = 9;
            label9.Text = "Poeni igrača 2";
            // 
            // label8
            // 
            label8.AutoSize = true;
            label8.Location = new Point(14, 130);
            label8.Name = "label8";
            label8.Size = new Size(102, 20);
            label8.TabIndex = 8;
            label8.Text = "Poeni igrača 1";
            // 
            // label7
            // 
            label7.AutoSize = true;
            label7.Location = new Point(14, 91);
            label7.Name = "label7";
            label7.Size = new Size(54, 20);
            label7.TabIndex = 7;
            label7.Text = "Igrač 2";
            // 
            // label6
            // 
            label6.AutoSize = true;
            label6.Location = new Point(14, 51);
            label6.Name = "label6";
            label6.Size = new Size(54, 20);
            label6.TabIndex = 6;
            label6.Text = "Igrač 1";
            // 
            // btnDodajPartiju
            // 
            btnDodajPartiju.Location = new Point(284, 478);
            btnDodajPartiju.Name = "btnDodajPartiju";
            btnDodajPartiju.Size = new Size(147, 29);
            btnDodajPartiju.TabIndex = 9;
            btnDodajPartiju.Text = "Dodaj partiju";
            btnDodajPartiju.UseVisualStyleBackColor = true;
            btnDodajPartiju.Click += btnDodajPartiju_Click;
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
            // gbPartija
            // 
            gbPartija.Controls.Add(numPoeniIgraca2);
            gbPartija.Controls.Add(numPoeniIgraca1);
            gbPartija.Controls.Add(numTrajanje);
            gbPartija.Controls.Add(label10);
            gbPartija.Controls.Add(cmbIgrac2);
            gbPartija.Controls.Add(cmbIgrac1);
            gbPartija.Controls.Add(label9);
            gbPartija.Controls.Add(label8);
            gbPartija.Controls.Add(label7);
            gbPartija.Controls.Add(label6);
            gbPartija.Location = new Point(12, 205);
            gbPartija.Name = "gbPartija";
            gbPartija.Size = new Size(425, 252);
            gbPartija.TabIndex = 8;
            gbPartija.TabStop = false;
            gbPartija.Text = "Partija";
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
            cmbIgra.Size = new Size(431, 28);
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
            cmbModerator.Size = new Size(431, 28);
            cmbModerator.TabIndex = 7;
            // 
            // txtNaziv
            // 
            txtNaziv.Location = new Point(21, 33);
            txtNaziv.Name = "txtNaziv";
            txtNaziv.Size = new Size(221, 27);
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
            label3.Location = new Point(21, 114);
            label3.Name = "label3";
            label3.Size = new Size(131, 20);
            label3.TabIndex = 2;
            label3.Text = "Datum održavanja";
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
            panel1.Location = new Point(12, 10);
            panel1.Name = "panel1";
            panel1.Size = new Size(873, 189);
            panel1.TabIndex = 6;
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
            // dgvPartije
            // 
            dgvPartije.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvPartije.Location = new Point(469, 205);
            dgvPartije.Name = "dgvPartije";
            dgvPartije.RowHeadersWidth = 51;
            dgvPartije.Size = new Size(867, 267);
            dgvPartije.TabIndex = 7;
            // 
            // btnObrisiPartiju
            // 
            btnObrisiPartiju.Location = new Point(1189, 478);
            btnObrisiPartiju.Name = "btnObrisiPartiju";
            btnObrisiPartiju.Size = new Size(147, 29);
            btnObrisiPartiju.TabIndex = 11;
            btnObrisiPartiju.Text = "Obriši partiju";
            btnObrisiPartiju.UseVisualStyleBackColor = true;
            btnObrisiPartiju.Click += btnObrisiPartiju_Click;
            // 
            // btnObrisiTurnir
            // 
            btnObrisiTurnir.Location = new Point(1034, 145);
            btnObrisiTurnir.Name = "btnObrisiTurnir";
            btnObrisiTurnir.Size = new Size(149, 40);
            btnObrisiTurnir.TabIndex = 12;
            btnObrisiTurnir.Text = "Obriši turnir";
            btnObrisiTurnir.UseVisualStyleBackColor = true;
            btnObrisiTurnir.Click += btnObrisiTurnir_Click;
            // 
            // btnSacuvajPromene
            // 
            btnSacuvajPromene.Location = new Point(1194, 75);
            btnSacuvajPromene.Name = "btnSacuvajPromene";
            btnSacuvajPromene.Size = new Size(149, 40);
            btnSacuvajPromene.TabIndex = 13;
            btnSacuvajPromene.Text = "Sačuvaj promene";
            btnSacuvajPromene.UseVisualStyleBackColor = true;
            btnSacuvajPromene.Click += btnSacuvajPromene_Click;
            // 
            // btnPotvrdiBrisanje
            // 
            btnPotvrdiBrisanje.Location = new Point(1194, 145);
            btnPotvrdiBrisanje.Name = "btnPotvrdiBrisanje";
            btnPotvrdiBrisanje.Size = new Size(149, 40);
            btnPotvrdiBrisanje.TabIndex = 14;
            btnPotvrdiBrisanje.Text = "Potvrdi brisanje";
            btnPotvrdiBrisanje.UseVisualStyleBackColor = true;
            btnPotvrdiBrisanje.Click += btnPotvrdiBrisanje_Click;
            // 
            // UpravljajTurnirom
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1355, 537);
            Controls.Add(btnPotvrdiBrisanje);
            Controls.Add(btnSacuvajPromene);
            Controls.Add(btnObrisiTurnir);
            Controls.Add(btnObrisiPartiju);
            Controls.Add(btnIzmeniTurnir);
            Controls.Add(btnDodajPartiju);
            Controls.Add(gbPartija);
            Controls.Add(panel1);
            Controls.Add(dgvPartije);
            Name = "UpravljajTurnirom";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "UpravljajTurnirom";
            Load += UpravljajTurnirom_Load;
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca2).EndInit();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca1).EndInit();
            ((System.ComponentModel.ISupportInitialize)numTrajanje).EndInit();
            gbPartija.ResumeLayout(false);
            gbPartija.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)numNagradniFond).EndInit();
            panel1.ResumeLayout(false);
            panel1.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)dgvPartije).EndInit();
            ResumeLayout(false);
        }

        #endregion

        private Button btnIzmeniTurnir;
        private NumericUpDown numPoeniIgraca2;
        private NumericUpDown numPoeniIgraca1;
        private NumericUpDown numTrajanje;
        private Label label10;
        private ComboBox cmbIgrac2;
        private ComboBox cmbIgrac1;
        private Label label9;
        private Label label8;
        private Label label7;
        private Label label6;
        private Button btnDodajPartiju;
        private Label label2;
        private GroupBox gbPartija;
        private DateTimePicker dtpDatum;
        private NumericUpDown numNagradniFond;
        private ComboBox cmbIgra;
        private Label label11;
        private ComboBox cmbModerator;
        private TextBox txtNaziv;
        private Label label4;
        private Label label3;
        private Panel panel1;
        private Label label1;
        private DataGridView dgvPartije;
        private Button btnObrisiPartiju;
        private Button btnObrisiTurnir;
        private Button btnSacuvajPromene;
        private Button btnPotvrdiBrisanje;
    }
}