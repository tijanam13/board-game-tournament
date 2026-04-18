namespace Forme
{
    partial class UpravljajIgrom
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
            dgvIgre = new DataGridView();
            btnZelimDaObrisem = new Button();
            btnZelimDaPromenim = new Button();
            label1 = new Label();
            label2 = new Label();
            label3 = new Label();
            btnPotvrdi = new Button();
            label4 = new Label();
            checkEkspanzija = new CheckBox();
            cmbOsnovnaIgra = new ComboBox();
            txtNaziv = new TextBox();
            txtKategorija = new TextBox();
            panelIgra = new Panel();
            ((System.ComponentModel.ISupportInitialize)dgvIgre).BeginInit();
            panelIgra.SuspendLayout();
            SuspendLayout();
            // 
            // dgvIgre
            // 
            dgvIgre.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvIgre.Location = new Point(58, 12);
            dgvIgre.Name = "dgvIgre";
            dgvIgre.RowHeadersWidth = 51;
            dgvIgre.Size = new Size(610, 188);
            dgvIgre.TabIndex = 0;
            // 
            // btnZelimDaObrisem
            // 
            btnZelimDaObrisem.Location = new Point(682, 113);
            btnZelimDaObrisem.Name = "btnZelimDaObrisem";
            btnZelimDaObrisem.Size = new Size(175, 29);
            btnZelimDaObrisem.TabIndex = 1;
            btnZelimDaObrisem.Text = "Želim da obrišem";
            btnZelimDaObrisem.UseVisualStyleBackColor = true;
            btnZelimDaObrisem.Click += btnZelimDaObrisem_Click;
            // 
            // btnZelimDaPromenim
            // 
            btnZelimDaPromenim.Location = new Point(682, 171);
            btnZelimDaPromenim.Name = "btnZelimDaPromenim";
            btnZelimDaPromenim.Size = new Size(175, 29);
            btnZelimDaPromenim.TabIndex = 2;
            btnZelimDaPromenim.Text = "Želim da promenim";
            btnZelimDaPromenim.UseVisualStyleBackColor = true;
            btnZelimDaPromenim.Click += btnZelimDaPromenim_Click;
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(10, 12);
            label1.Name = "label1";
            label1.Size = new Size(46, 20);
            label1.TabIndex = 3;
            label1.Text = "Naziv";
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(245, 35);
            label2.Name = "label2";
            label2.Size = new Size(128, 20);
            label2.TabIndex = 4;
            label2.Text = "Ovo je ekspanzija:";
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(10, 79);
            label3.Name = "label3";
            label3.Size = new Size(78, 20);
            label3.TabIndex = 5;
            label3.Text = "Kategorija";
            // 
            // btnPotvrdi
            // 
            btnPotvrdi.Location = new Point(497, 93);
            btnPotvrdi.Name = "btnPotvrdi";
            btnPotvrdi.Size = new Size(98, 37);
            btnPotvrdi.TabIndex = 7;
            btnPotvrdi.Text = "Potvrdi";
            btnPotvrdi.UseVisualStyleBackColor = true;
            btnPotvrdi.Click += btnPotvrdi_Click;
            // 
            // label4
            // 
            label4.AutoSize = true;
            label4.Location = new Point(245, 79);
            label4.Name = "label4";
            label4.Size = new Size(96, 20);
            label4.TabIndex = 8;
            label4.Text = "Osnovna igra";
            // 
            // checkEkspanzija
            // 
            checkEkspanzija.AutoSize = true;
            checkEkspanzija.Location = new Point(396, 38);
            checkEkspanzija.Name = "checkEkspanzija";
            checkEkspanzija.Size = new Size(18, 17);
            checkEkspanzija.TabIndex = 9;
            checkEkspanzija.UseVisualStyleBackColor = true;
            // 
            // cmbOsnovnaIgra
            // 
            cmbOsnovnaIgra.FormattingEnabled = true;
            cmbOsnovnaIgra.Location = new Point(245, 102);
            cmbOsnovnaIgra.Name = "cmbOsnovnaIgra";
            cmbOsnovnaIgra.Size = new Size(169, 28);
            cmbOsnovnaIgra.TabIndex = 10;
            // 
            // txtNaziv
            // 
            txtNaziv.Location = new Point(10, 35);
            txtNaziv.Name = "txtNaziv";
            txtNaziv.Size = new Size(125, 27);
            txtNaziv.TabIndex = 11;
            // 
            // txtKategorija
            // 
            txtKategorija.Location = new Point(10, 102);
            txtKategorija.Name = "txtKategorija";
            txtKategorija.Size = new Size(125, 27);
            txtKategorija.TabIndex = 12;
            // 
            // panelIgra
            // 
            panelIgra.Controls.Add(txtKategorija);
            panelIgra.Controls.Add(btnPotvrdi);
            panelIgra.Controls.Add(cmbOsnovnaIgra);
            panelIgra.Controls.Add(txtNaziv);
            panelIgra.Controls.Add(label4);
            panelIgra.Controls.Add(checkEkspanzija);
            panelIgra.Controls.Add(label3);
            panelIgra.Controls.Add(label1);
            panelIgra.Controls.Add(label2);
            panelIgra.Location = new Point(58, 246);
            panelIgra.Name = "panelIgra";
            panelIgra.Size = new Size(610, 145);
            panelIgra.TabIndex = 13;
            // 
            // UpravljajIgrom
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1016, 417);
            Controls.Add(panelIgra);
            Controls.Add(btnZelimDaPromenim);
            Controls.Add(btnZelimDaObrisem);
            Controls.Add(dgvIgre);
            Name = "UpravljajIgrom";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "UpravljajIgrom";
            Load += UpravljajIgrom_Load;
            ((System.ComponentModel.ISupportInitialize)dgvIgre).EndInit();
            panelIgra.ResumeLayout(false);
            panelIgra.PerformLayout();
            ResumeLayout(false);
        }

        #endregion

        private DataGridView dgvIgre;
        private Button btnZelimDaObrisem;
        private Button btnZelimDaPromenim;
        private Label label1;
        private Label label2;
        private Label label3;
        private Button btnPromeni;
        private Button btnPotvrdi;
        private Label label4;
        private CheckBox checkEkspanzija;
        private ComboBox cmbOsnovnaIgra;
        private TextBox txtNaziv;
        private TextBox txtKategorija;
        private Panel panelIgra;
    }
}