namespace Forme
{
    partial class DodajTurnir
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
            panel1 = new Panel();
            dtpDatum = new DateTimePicker();
            numNagradniFond = new NumericUpDown();
            cmbIgra = new ComboBox();
            label11 = new Label();
            cmbModerator = new ComboBox();
            txtNaziv = new TextBox();
            label4 = new Label();
            label3 = new Label();
            label2 = new Label();
            label1 = new Label();
            dgvPartije = new DataGridView();
            groupBoxPartija = new GroupBox();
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
            btnDodajTurnir = new Button();
            btnObrisiPartiju = new Button();
            panel1.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)numNagradniFond).BeginInit();
            ((System.ComponentModel.ISupportInitialize)dgvPartije).BeginInit();
            groupBoxPartija.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca2).BeginInit();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca1).BeginInit();
            ((System.ComponentModel.ISupportInitialize)numTrajanje).BeginInit();
            SuspendLayout();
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
            panel1.Location = new Point(12, 12);
            panel1.Name = "panel1";
            panel1.Size = new Size(743, 189);
            panel1.TabIndex = 0;
            // 
            // dtpDatum
            // 
            dtpDatum.Location = new Point(18, 152);
            dtpDatum.Name = "dtpDatum";
            dtpDatum.Size = new Size(221, 27);
            dtpDatum.TabIndex = 6;
            // 
            // numNagradniFond
            // 
            numNagradniFond.DecimalPlaces = 2;
            numNagradniFond.Location = new Point(18, 100);
            numNagradniFond.Name = "numNagradniFond";
            numNagradniFond.Size = new Size(221, 27);
            numNagradniFond.TabIndex = 17;
            // 
            // cmbIgra
            // 
            cmbIgra.FormattingEnabled = true;
            cmbIgra.Location = new Point(275, 154);
            cmbIgra.Name = "cmbIgra";
            cmbIgra.Size = new Size(414, 28);
            cmbIgra.TabIndex = 10;
            // 
            // label11
            // 
            label11.AutoSize = true;
            label11.Location = new Point(275, 131);
            label11.Name = "label11";
            label11.Size = new Size(35, 20);
            label11.TabIndex = 9;
            label11.Text = "Igra";
            // 
            // cmbModerator
            // 
            cmbModerator.FormattingEnabled = true;
            cmbModerator.Location = new Point(275, 99);
            cmbModerator.Name = "cmbModerator";
            cmbModerator.Size = new Size(414, 28);
            cmbModerator.TabIndex = 7;
            // 
            // txtNaziv
            // 
            txtNaziv.Location = new Point(18, 45);
            txtNaziv.Name = "txtNaziv";
            txtNaziv.Size = new Size(671, 27);
            txtNaziv.TabIndex = 1;
            // 
            // label4
            // 
            label4.AutoSize = true;
            label4.Location = new Point(275, 76);
            label4.Name = "label4";
            label4.Size = new Size(80, 20);
            label4.TabIndex = 3;
            label4.Text = "Moderator";
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(18, 126);
            label3.Name = "label3";
            label3.Size = new Size(131, 20);
            label3.TabIndex = 2;
            label3.Text = "Datum održavanja";
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(18, 77);
            label2.Name = "label2";
            label2.Size = new Size(106, 20);
            label2.TabIndex = 1;
            label2.Text = "Nagradni fond";
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(18, 22);
            label1.Name = "label1";
            label1.Size = new Size(46, 20);
            label1.TabIndex = 0;
            label1.Text = "Naziv";
            // 
            // dgvPartije
            // 
            dgvPartije.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvPartije.Location = new Point(441, 207);
            dgvPartije.Name = "dgvPartije";
            dgvPartije.RowHeadersWidth = 51;
            dgvPartije.Size = new Size(881, 227);
            dgvPartije.TabIndex = 1;
            // 
            // groupBoxPartija
            // 
            groupBoxPartija.Controls.Add(numPoeniIgraca2);
            groupBoxPartija.Controls.Add(numPoeniIgraca1);
            groupBoxPartija.Controls.Add(numTrajanje);
            groupBoxPartija.Controls.Add(label10);
            groupBoxPartija.Controls.Add(cmbIgrac2);
            groupBoxPartija.Controls.Add(cmbIgrac1);
            groupBoxPartija.Controls.Add(label9);
            groupBoxPartija.Controls.Add(label8);
            groupBoxPartija.Controls.Add(label7);
            groupBoxPartija.Controls.Add(label6);
            groupBoxPartija.Location = new Point(12, 207);
            groupBoxPartija.Name = "groupBoxPartija";
            groupBoxPartija.Size = new Size(409, 227);
            groupBoxPartija.TabIndex = 3;
            groupBoxPartija.TabStop = false;
            groupBoxPartija.Text = "Partija";
            // 
            // numPoeniIgraca2
            // 
            numPoeniIgraca2.DecimalPlaces = 2;
            numPoeniIgraca2.Location = new Point(124, 155);
            numPoeniIgraca2.Name = "numPoeniIgraca2";
            numPoeniIgraca2.Size = new Size(150, 27);
            numPoeniIgraca2.TabIndex = 16;
            // 
            // numPoeniIgraca1
            // 
            numPoeniIgraca1.DecimalPlaces = 2;
            numPoeniIgraca1.Location = new Point(124, 117);
            numPoeniIgraca1.Name = "numPoeniIgraca1";
            numPoeniIgraca1.Size = new Size(150, 27);
            numPoeniIgraca1.TabIndex = 15;
            // 
            // numTrajanje
            // 
            numTrajanje.DecimalPlaces = 2;
            numTrajanje.Location = new Point(123, 192);
            numTrajanje.Name = "numTrajanje";
            numTrajanje.Size = new Size(150, 27);
            numTrajanje.TabIndex = 9;
            // 
            // label10
            // 
            label10.AutoSize = true;
            label10.Location = new Point(10, 192);
            label10.Name = "label10";
            label10.Size = new Size(100, 20);
            label10.TabIndex = 14;
            label10.Text = "Trajanje (min)";
            // 
            // cmbIgrac2
            // 
            cmbIgrac2.FormattingEnabled = true;
            cmbIgrac2.Location = new Point(123, 78);
            cmbIgrac2.Name = "cmbIgrac2";
            cmbIgrac2.Size = new Size(280, 28);
            cmbIgrac2.TabIndex = 11;
            // 
            // cmbIgrac1
            // 
            cmbIgrac1.FormattingEnabled = true;
            cmbIgrac1.Location = new Point(123, 38);
            cmbIgrac1.Name = "cmbIgrac1";
            cmbIgrac1.Size = new Size(280, 28);
            cmbIgrac1.TabIndex = 10;
            // 
            // label9
            // 
            label9.AutoSize = true;
            label9.Location = new Point(10, 155);
            label9.Name = "label9";
            label9.Size = new Size(102, 20);
            label9.TabIndex = 9;
            label9.Text = "Poeni igrača 2";
            // 
            // label8
            // 
            label8.AutoSize = true;
            label8.Location = new Point(10, 117);
            label8.Name = "label8";
            label8.Size = new Size(102, 20);
            label8.TabIndex = 8;
            label8.Text = "Poeni igrača 1";
            // 
            // label7
            // 
            label7.AutoSize = true;
            label7.Location = new Point(10, 78);
            label7.Name = "label7";
            label7.Size = new Size(54, 20);
            label7.TabIndex = 7;
            label7.Text = "Igrač 2";
            // 
            // label6
            // 
            label6.AutoSize = true;
            label6.Location = new Point(10, 38);
            label6.Name = "label6";
            label6.Size = new Size(54, 20);
            label6.TabIndex = 6;
            label6.Text = "Igrač 1";
            // 
            // btnDodajPartiju
            // 
            btnDodajPartiju.Location = new Point(274, 452);
            btnDodajPartiju.Name = "btnDodajPartiju";
            btnDodajPartiju.Size = new Size(147, 29);
            btnDodajPartiju.TabIndex = 4;
            btnDodajPartiju.Text = "Dodaj partiju";
            btnDodajPartiju.UseVisualStyleBackColor = true;
            btnDodajPartiju.Click += btnDodajPartiju_Click;
            // 
            // btnDodajTurnir
            // 
            btnDodajTurnir.Location = new Point(1173, 151);
            btnDodajTurnir.Name = "btnDodajTurnir";
            btnDodajTurnir.Size = new Size(149, 40);
            btnDodajTurnir.TabIndex = 5;
            btnDodajTurnir.Text = "Sačuvaj turnir";
            btnDodajTurnir.UseVisualStyleBackColor = true;
            btnDodajTurnir.Click += btnDodajTurnir_Click;
            // 
            // btnObrisiPartiju
            // 
            btnObrisiPartiju.Location = new Point(1175, 452);
            btnObrisiPartiju.Name = "btnObrisiPartiju";
            btnObrisiPartiju.Size = new Size(147, 29);
            btnObrisiPartiju.TabIndex = 6;
            btnObrisiPartiju.Text = "Obriši partiju";
            btnObrisiPartiju.UseVisualStyleBackColor = true;
            btnObrisiPartiju.Click += btnObrisiPartiju_Click;
            // 
            // DodajTurnir
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1334, 531);
            Controls.Add(btnObrisiPartiju);
            Controls.Add(btnDodajTurnir);
            Controls.Add(btnDodajPartiju);
            Controls.Add(groupBoxPartija);
            Controls.Add(dgvPartije);
            Controls.Add(panel1);
            Name = "DodajTurnir";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "DodajTurnir";
            Load += DodajTurnir_Load;
            panel1.ResumeLayout(false);
            panel1.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)numNagradniFond).EndInit();
            ((System.ComponentModel.ISupportInitialize)dgvPartije).EndInit();
            groupBoxPartija.ResumeLayout(false);
            groupBoxPartija.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca2).EndInit();
            ((System.ComponentModel.ISupportInitialize)numPoeniIgraca1).EndInit();
            ((System.ComponentModel.ISupportInitialize)numTrajanje).EndInit();
            ResumeLayout(false);
        }

        #endregion

        private Panel panel1;
        private Label label2;
        private Label label1;
        private ComboBox cmbModerator;
        private TextBox txtNaziv;
        private Label label4;
        private Label label3;
        private DataGridView dgvPartije;
        private GroupBox groupBoxPartija;
        private Button btnDodajPartiju;
        private Button btnDodajTurnir;
        private ComboBox cmbIgrac2;
        private ComboBox cmbIgrac1;
        private Label label9;
        private Label label8;
        private Label label7;
        private Label label6;
        private Label label10;
        private NumericUpDown numPoeniIgraca2;
        private NumericUpDown numPoeniIgraca1;
        private NumericUpDown numTrajanje;
        private ComboBox cmbIgra;
        private Label label11;
        private NumericUpDown numNagradniFond;
        private DateTimePicker dtpDatum;
        private Button btnObrisiPartiju;
    }
}