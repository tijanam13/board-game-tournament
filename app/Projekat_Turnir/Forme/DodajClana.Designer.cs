namespace Forme
{
    partial class DodajClana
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
            cbRegistruj = new CheckBox();
            label6 = new Label();
            btnDodaj = new Button();
            txtSpecificno = new TextBox();
            lblSpecificno = new Label();
            txtLozinka = new TextBox();
            cmbUloga = new ComboBox();
            txtKorisnickoIme = new TextBox();
            txtBrojTelefona = new TextBox();
            txtPrezime = new TextBox();
            txtIme = new TextBox();
            label5 = new Label();
            lblLozinka = new Label();
            lblKorisnickoIme = new Label();
            label2 = new Label();
            Prez = new Label();
            label1 = new Label();
            SuspendLayout();
            // 
            // cbRegistruj
            // 
            cbRegistruj.AutoSize = true;
            cbRegistruj.Location = new Point(526, 128);
            cbRegistruj.Name = "cbRegistruj";
            cbRegistruj.Size = new Size(50, 24);
            cbRegistruj.TabIndex = 48;
            cbRegistruj.Text = "Da";
            cbRegistruj.UseVisualStyleBackColor = true;
            cbRegistruj.CheckedChanged += cbRegistruj_CheckedChanged;
            // 
            // label6
            // 
            label6.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label6.Location = new Point(451, 100);
            label6.Name = "label6";
            label6.Size = new Size(204, 25);
            label6.TabIndex = 47;
            label6.Text = "Želim da registrujem člana?";
            // 
            // btnDodaj
            // 
            btnDodaj.Location = new Point(451, 391);
            btnDodaj.Name = "btnDodaj";
            btnDodaj.Size = new Size(204, 48);
            btnDodaj.TabIndex = 46;
            btnDodaj.Text = "Dodaj člana";
            btnDodaj.UseVisualStyleBackColor = true;
            btnDodaj.Click += btnDodaj_Click;
            // 
            // txtSpecificno
            // 
            txtSpecificno.Location = new Point(32, 412);
            txtSpecificno.Name = "txtSpecificno";
            txtSpecificno.Size = new Size(204, 27);
            txtSpecificno.TabIndex = 45;
            // 
            // lblSpecificno
            // 
            lblSpecificno.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            lblSpecificno.Location = new Point(32, 374);
            lblSpecificno.Name = "lblSpecificno";
            lblSpecificno.Size = new Size(212, 25);
            lblSpecificno.TabIndex = 44;
            lblSpecificno.Text = "Specifican podatak";
            // 
            // txtLozinka
            // 
            txtLozinka.Location = new Point(451, 319);
            txtLozinka.Name = "txtLozinka";
            txtLozinka.Size = new Size(204, 27);
            txtLozinka.TabIndex = 43;
            txtLozinka.UseSystemPasswordChar = true;
            // 
            // cmbUloga
            // 
            cmbUloga.FormattingEnabled = true;
            cmbUloga.Location = new Point(32, 319);
            cmbUloga.Name = "cmbUloga";
            cmbUloga.Size = new Size(151, 28);
            cmbUloga.TabIndex = 42;
            cmbUloga.SelectedIndexChanged += cmbUloga_SelectedIndexChanged;
            // 
            // txtKorisnickoIme
            // 
            txtKorisnickoIme.Location = new Point(451, 223);
            txtKorisnickoIme.Name = "txtKorisnickoIme";
            txtKorisnickoIme.Size = new Size(204, 27);
            txtKorisnickoIme.TabIndex = 41;
            // 
            // txtBrojTelefona
            // 
            txtBrojTelefona.Location = new Point(32, 223);
            txtBrojTelefona.Name = "txtBrojTelefona";
            txtBrojTelefona.Size = new Size(204, 27);
            txtBrojTelefona.TabIndex = 40;
            // 
            // txtPrezime
            // 
            txtPrezime.Location = new Point(32, 139);
            txtPrezime.Name = "txtPrezime";
            txtPrezime.Size = new Size(204, 27);
            txtPrezime.TabIndex = 39;
            // 
            // txtIme
            // 
            txtIme.Location = new Point(32, 56);
            txtIme.Name = "txtIme";
            txtIme.Size = new Size(204, 27);
            txtIme.TabIndex = 38;
            // 
            // label5
            // 
            label5.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label5.Location = new Point(32, 282);
            label5.Name = "label5";
            label5.Size = new Size(142, 25);
            label5.TabIndex = 37;
            label5.Text = "Uloga";
            // 
            // lblLozinka
            // 
            lblLozinka.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            lblLozinka.Location = new Point(451, 282);
            lblLozinka.Name = "lblLozinka";
            lblLozinka.Size = new Size(142, 25);
            lblLozinka.TabIndex = 36;
            lblLozinka.Text = "Lozinka";
            // 
            // lblKorisnickoIme
            // 
            lblKorisnickoIme.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            lblKorisnickoIme.Location = new Point(451, 183);
            lblKorisnickoIme.Name = "lblKorisnickoIme";
            lblKorisnickoIme.Size = new Size(204, 25);
            lblKorisnickoIme.TabIndex = 35;
            lblKorisnickoIme.Text = "Korisničko ime";
            // 
            // label2
            // 
            label2.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label2.Location = new Point(32, 195);
            label2.Name = "label2";
            label2.Size = new Size(142, 25);
            label2.TabIndex = 34;
            label2.Text = "Broj telefona";
            // 
            // Prez
            // 
            Prez.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            Prez.Location = new Point(32, 111);
            Prez.Name = "Prez";
            Prez.Size = new Size(142, 25);
            Prez.TabIndex = 33;
            Prez.Text = "Prezime";
            // 
            // label1
            // 
            label1.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label1.Location = new Point(32, 28);
            label1.Name = "label1";
            label1.Size = new Size(50, 25);
            label1.TabIndex = 32;
            label1.Text = "Ime";
            // 
            // DodajClana
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(725, 503);
            Controls.Add(cbRegistruj);
            Controls.Add(label6);
            Controls.Add(btnDodaj);
            Controls.Add(txtSpecificno);
            Controls.Add(lblSpecificno);
            Controls.Add(txtLozinka);
            Controls.Add(cmbUloga);
            Controls.Add(txtKorisnickoIme);
            Controls.Add(txtBrojTelefona);
            Controls.Add(txtPrezime);
            Controls.Add(txtIme);
            Controls.Add(label5);
            Controls.Add(lblLozinka);
            Controls.Add(lblKorisnickoIme);
            Controls.Add(label2);
            Controls.Add(Prez);
            Controls.Add(label1);
            Name = "DodajClana";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "DodajClana";
            Load += DodajClana_Load;
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private CheckBox cbRegistruj;
        private Label label6;
        private Button btnDodaj;
        private TextBox txtSpecificno;
        private Label lblSpecificno;
        private TextBox txtLozinka;
        private ComboBox cmbUloga;
        private TextBox txtKorisnickoIme;
        private TextBox txtBrojTelefona;
        private TextBox txtPrezime;
        private TextBox txtIme;
        private Label label5;
        private Label lblLozinka;
        private Label lblKorisnickoIme;
        private Label label2;
        private Label Prez;
        private Label label1;
    }
}