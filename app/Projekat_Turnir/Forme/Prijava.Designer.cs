namespace Forme
{
    partial class Prijava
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
            txtKorisnickoIme = new TextBox();
            txtLozinka = new TextBox();
            btnPrijava = new Button();
            linkRegistracija = new LinkLabel();
            SuspendLayout();
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(97, 58);
            label1.Name = "label1";
            label1.Size = new Size(106, 20);
            label1.TabIndex = 0;
            label1.Text = "Korisničko ime";
            label1.Click += label1_Click;
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(97, 182);
            label2.Name = "label2";
            label2.Size = new Size(59, 20);
            label2.TabIndex = 1;
            label2.Text = "Lozinka";
            // 
            // txtKorisnickoIme
            // 
            txtKorisnickoIme.Location = new Point(97, 108);
            txtKorisnickoIme.Name = "txtKorisnickoIme";
            txtKorisnickoIme.Size = new Size(223, 27);
            txtKorisnickoIme.TabIndex = 2;
            // 
            // txtLozinka
            // 
            txtLozinka.Location = new Point(97, 232);
            txtLozinka.Name = "txtLozinka";
            txtLozinka.Size = new Size(223, 27);
            txtLozinka.TabIndex = 3;
            txtLozinka.UseSystemPasswordChar = true;
            // 
            // btnPrijava
            // 
            btnPrijava.Location = new Point(132, 320);
            btnPrijava.Name = "btnPrijava";
            btnPrijava.Size = new Size(145, 49);
            btnPrijava.TabIndex = 4;
            btnPrijava.Text = "Prijavi se";
            btnPrijava.UseVisualStyleBackColor = true;
            btnPrijava.Click += btnPrijava_Click;
            // 
            // linkRegistracija
            // 
            linkRegistracija.AutoSize = true;
            linkRegistracija.Location = new Point(87, 387);
            linkRegistracija.Name = "linkRegistracija";
            linkRegistracija.Size = new Size(244, 20);
            linkRegistracija.TabIndex = 5;
            linkRegistracija.TabStop = true;
            linkRegistracija.Text = "Nemate nalog? Registrujte se ovde.";
            linkRegistracija.LinkClicked += linkRegistracija_LinkClicked;
            // 
            // Prijava
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(432, 450);
            Controls.Add(linkRegistracija);
            Controls.Add(btnPrijava);
            Controls.Add(txtLozinka);
            Controls.Add(txtKorisnickoIme);
            Controls.Add(label2);
            Controls.Add(label1);
            Name = "Prijava";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "Prijava";
            Load += Prijava_Load;
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Label label1;
        private Label label2;
        private TextBox txtKorisnickoIme;
        private TextBox txtLozinka;
        private Button btnPrijava;
        private LinkLabel linkRegistracija;
    }
}