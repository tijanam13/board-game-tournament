namespace Forme
{
    partial class Registracija
    {
        /// <summary>
        ///  Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        ///  Clean up any resources being used.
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
        ///  Required method for Designer support - do not modify
        ///  the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            fileSystemWatcher1 = new FileSystemWatcher();
            label1 = new Label();
            Prez = new Label();
            label2 = new Label();
            label3 = new Label();
            label4 = new Label();
            label5 = new Label();
            txtIme = new TextBox();
            txtPrezime = new TextBox();
            txtBrojTelefona = new TextBox();
            txtKorisnickoIme = new TextBox();
            cmbUloga = new ComboBox();
            txtLozinka = new TextBox();
            lblSpecificno = new Label();
            txtSpecificno = new TextBox();
            btnRegistracija = new Button();
            ((System.ComponentModel.ISupportInitialize)fileSystemWatcher1).BeginInit();
            SuspendLayout();
            // 
            // fileSystemWatcher1
            // 
            fileSystemWatcher1.EnableRaisingEvents = true;
            fileSystemWatcher1.SynchronizingObject = this;
            // 
            // label1
            // 
            label1.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label1.Location = new Point(58, 39);
            label1.Name = "label1";
            label1.Size = new Size(50, 25);
            label1.TabIndex = 0;
            label1.Text = "Ime";
            // 
            // Prez
            // 
            Prez.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            Prez.Location = new Point(58, 122);
            Prez.Name = "Prez";
            Prez.Size = new Size(142, 25);
            Prez.TabIndex = 1;
            Prez.Text = "Prezime";
            // 
            // label2
            // 
            label2.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label2.Location = new Point(58, 206);
            label2.Name = "label2";
            label2.Size = new Size(142, 25);
            label2.TabIndex = 2;
            label2.Text = "Broj telefona";
            // 
            // label3
            // 
            label3.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label3.Location = new Point(58, 293);
            label3.Name = "label3";
            label3.Size = new Size(204, 25);
            label3.TabIndex = 3;
            label3.Text = "Korisničko ime";
            // 
            // label4
            // 
            label4.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label4.Location = new Point(58, 375);
            label4.Name = "label4";
            label4.Size = new Size(142, 25);
            label4.TabIndex = 4;
            label4.Text = "Lozinka";
            // 
            // label5
            // 
            label5.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            label5.Location = new Point(58, 451);
            label5.Name = "label5";
            label5.Size = new Size(142, 25);
            label5.TabIndex = 5;
            label5.Text = "Uloga";
            // 
            // txtIme
            // 
            txtIme.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            txtIme.Location = new Point(58, 67);
            txtIme.Name = "txtIme";
            txtIme.Size = new Size(383, 27);
            txtIme.TabIndex = 6;
            // 
            // txtPrezime
            // 
            txtPrezime.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            txtPrezime.Location = new Point(58, 150);
            txtPrezime.Name = "txtPrezime";
            txtPrezime.Size = new Size(383, 27);
            txtPrezime.TabIndex = 7;
            // 
            // txtBrojTelefona
            // 
            txtBrojTelefona.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            txtBrojTelefona.Location = new Point(58, 234);
            txtBrojTelefona.Name = "txtBrojTelefona";
            txtBrojTelefona.Size = new Size(383, 27);
            txtBrojTelefona.TabIndex = 8;
            // 
            // txtKorisnickoIme
            // 
            txtKorisnickoIme.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            txtKorisnickoIme.Location = new Point(58, 321);
            txtKorisnickoIme.Name = "txtKorisnickoIme";
            txtKorisnickoIme.Size = new Size(383, 27);
            txtKorisnickoIme.TabIndex = 9;
            // 
            // cmbUloga
            // 
            cmbUloga.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            cmbUloga.FormattingEnabled = true;
            cmbUloga.Location = new Point(58, 479);
            cmbUloga.Name = "cmbUloga";
            cmbUloga.Size = new Size(151, 28);
            cmbUloga.TabIndex = 10;
            // 
            // txtLozinka
            // 
            txtLozinka.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            txtLozinka.Location = new Point(58, 403);
            txtLozinka.Name = "txtLozinka";
            txtLozinka.Size = new Size(383, 27);
            txtLozinka.TabIndex = 11;
            txtLozinka.UseSystemPasswordChar = true;
            // 
            // lblSpecificno
            // 
            lblSpecificno.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            lblSpecificno.Location = new Point(650, 167);
            lblSpecificno.Name = "lblSpecificno";
            lblSpecificno.Size = new Size(149, 25);
            lblSpecificno.TabIndex = 12;
            lblSpecificno.Text = "Specifičan podatak";
            // 
            // txtSpecificno
            // 
            txtSpecificno.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            txtSpecificno.Location = new Point(524, 209);
            txtSpecificno.Name = "txtSpecificno";
            txtSpecificno.Size = new Size(383, 27);
            txtSpecificno.TabIndex = 13;
            // 
            // btnRegistracija
            // 
            btnRegistracija.Font = new Font("Segoe UI", 9F, FontStyle.Regular, GraphicsUnit.Point, 0);
            btnRegistracija.Location = new Point(625, 279);
            btnRegistracija.Name = "btnRegistracija";
            btnRegistracija.Size = new Size(174, 57);
            btnRegistracija.TabIndex = 14;
            btnRegistracija.Text = "Registruj se";
            btnRegistracija.UseVisualStyleBackColor = true;
            btnRegistracija.Click += btnRegistracija_Click;
            // 
            // Registracija
            // 
            AutoScaleDimensions = new SizeF(8F, 17F);
            AutoScaleMode = AutoScaleMode.Font;
            BackColor = SystemColors.Control;
            ClientSize = new Size(932, 603);
            Controls.Add(btnRegistracija);
            Controls.Add(txtSpecificno);
            Controls.Add(lblSpecificno);
            Controls.Add(txtLozinka);
            Controls.Add(cmbUloga);
            Controls.Add(txtKorisnickoIme);
            Controls.Add(txtBrojTelefona);
            Controls.Add(txtPrezime);
            Controls.Add(txtIme);
            Controls.Add(label5);
            Controls.Add(label4);
            Controls.Add(label3);
            Controls.Add(label2);
            Controls.Add(Prez);
            Controls.Add(label1);
            Font = new Font("Century Gothic", 7.8F, FontStyle.Regular, GraphicsUnit.Point, 0);
            Name = "Registracija";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "Form1";
            Load += Registracija_Load;
            ((System.ComponentModel.ISupportInitialize)fileSystemWatcher1).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private FileSystemWatcher fileSystemWatcher1;
        private Label label1;
        private Label label4;
        private Label label3;
        private Label label2;
        private Label Prez;
        private Label label5;
        private TextBox txtPrezime;
        private TextBox txtIme;
        private TextBox txtKorisnickoIme;
        private TextBox txtBrojTelefona;
        private ComboBox cmbUloga;
        private TextBox txtLozinka;
        private Label lblSpecificno;
        private TextBox txtSpecificno;
        private Button btnRegistracija;
    }
}
