namespace Forme
{
    partial class DodajIgru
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
            label1 = new Label();
            label2 = new Label();
            label3 = new Label();
            label4 = new Label();
            txtNaziv = new TextBox();
            txtKategorija = new TextBox();
            checkEkspanzija = new CheckBox();
            cmbOsnovnaIgra = new ComboBox();
            btnSacuvaj = new Button();
            SuspendLayout();
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(48, 40);
            label1.Name = "label1";
            label1.Size = new Size(46, 20);
            label1.TabIndex = 0;
            label1.Text = "Naziv";
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(48, 116);
            label2.Name = "label2";
            label2.Size = new Size(78, 20);
            label2.TabIndex = 1;
            label2.Text = "Kategorija";
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(48, 214);
            label3.Name = "label3";
            label3.Size = new Size(128, 20);
            label3.TabIndex = 2;
            label3.Text = "Ovo je ekspanzija:";
            // 
            // label4
            // 
            label4.AutoSize = true;
            label4.Location = new Point(48, 265);
            label4.Name = "label4";
            label4.Size = new Size(96, 20);
            label4.TabIndex = 3;
            label4.Text = "Osnovna igra";
            // 
            // txtNaziv
            // 
            txtNaziv.Location = new Point(48, 75);
            txtNaziv.Name = "txtNaziv";
            txtNaziv.Size = new Size(394, 27);
            txtNaziv.TabIndex = 4;
            // 
            // txtKategorija
            // 
            txtKategorija.Location = new Point(48, 153);
            txtKategorija.Name = "txtKategorija";
            txtKategorija.Size = new Size(394, 27);
            txtKategorija.TabIndex = 5;
            // 
            // checkEkspanzija
            // 
            checkEkspanzija.AutoSize = true;
            checkEkspanzija.Location = new Point(197, 217);
            checkEkspanzija.Name = "checkEkspanzija";
            checkEkspanzija.Size = new Size(18, 17);
            checkEkspanzija.TabIndex = 6;
            checkEkspanzija.UseVisualStyleBackColor = true;
            checkEkspanzija.CheckedChanged += chbJesteEkspanzija_CheckedChanged;
            // 
            // cmbOsnovnaIgra
            // 
            cmbOsnovnaIgra.FormattingEnabled = true;
            cmbOsnovnaIgra.Location = new Point(48, 304);
            cmbOsnovnaIgra.Name = "cmbOsnovnaIgra";
            cmbOsnovnaIgra.Size = new Size(394, 28);
            cmbOsnovnaIgra.TabIndex = 7;
            // 
            // btnSacuvaj
            // 
            btnSacuvaj.Location = new Point(512, 295);
            btnSacuvaj.Name = "btnSacuvaj";
            btnSacuvaj.Size = new Size(140, 45);
            btnSacuvaj.TabIndex = 8;
            btnSacuvaj.Text = "Sačuvaj";
            btnSacuvaj.UseVisualStyleBackColor = true;
            btnSacuvaj.Click += btnSacuvaj_Click;
            // 
            // DodajIgru
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(800, 450);
            Controls.Add(btnSacuvaj);
            Controls.Add(cmbOsnovnaIgra);
            Controls.Add(checkEkspanzija);
            Controls.Add(txtKategorija);
            Controls.Add(txtNaziv);
            Controls.Add(label4);
            Controls.Add(label3);
            Controls.Add(label2);
            Controls.Add(label1);
            Name = "DodajIgru";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "DodajIgru";
            Load += DodajIgru_Load;
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Label label1;
        private Label label2;
        private Label label3;
        private Label label4;
        private TextBox txtNaziv;
        private TextBox txtKategorija;
        private CheckBox checkEkspanzija;
        private ComboBox cmbOsnovnaIgra;
        private Button btnSacuvaj;
    }
}