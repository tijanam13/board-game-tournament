namespace Forme
{
    partial class GlavnaForma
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
            menuStrip1 = new MenuStrip();
            igraToolStripMenuItem = new ToolStripMenuItem();
            menuIgraPrikazi = new ToolStripMenuItem();
            menuIgraDodaj = new ToolStripMenuItem();
            menuIgraUpravljaj = new ToolStripMenuItem();
            turnirToolStripMenuItem1 = new ToolStripMenuItem();
            menuDodajTurnir = new ToolStripMenuItem();
            menuPrikaziTurnir = new ToolStripMenuItem();
            članToolStripMenuItem = new ToolStripMenuItem();
            menuClanDodaj = new ToolStripMenuItem();
            menuClanPrikazi = new ToolStripMenuItem();
            menuUcesce = new ToolStripMenuItem();
            menuUcescePrikaziIgraci = new ToolStripMenuItem();
            menuUcescePrikaziModerator = new ToolStripMenuItem();
            menuStatistika = new ToolStripMenuItem();
            statusStrip1 = new StatusStrip();
            lblInfo = new ToolStripStatusLabel();
            toolStripStatusLabel1 = new ToolStripStatusLabel();
            btnOdlogujSe = new Button();
            menuStrip1.SuspendLayout();
            statusStrip1.SuspendLayout();
            SuspendLayout();
            // 
            // menuStrip1
            // 
            menuStrip1.ImageScalingSize = new Size(20, 20);
            menuStrip1.Items.AddRange(new ToolStripItem[] { igraToolStripMenuItem, turnirToolStripMenuItem1, članToolStripMenuItem, menuUcesce, menuStatistika });
            menuStrip1.Location = new Point(0, 0);
            menuStrip1.Name = "menuStrip1";
            menuStrip1.Size = new Size(697, 28);
            menuStrip1.TabIndex = 0;
            menuStrip1.Text = "menuStrip1";
            // 
            // igraToolStripMenuItem
            // 
            igraToolStripMenuItem.DropDownItems.AddRange(new ToolStripItem[] { menuIgraPrikazi, menuIgraDodaj, menuIgraUpravljaj });
            igraToolStripMenuItem.Name = "igraToolStripMenuItem";
            igraToolStripMenuItem.Size = new Size(49, 24);
            igraToolStripMenuItem.Text = "Igra";
            // 
            // menuIgraPrikazi
            // 
            menuIgraPrikazi.Name = "menuIgraPrikazi";
            menuIgraPrikazi.Size = new Size(151, 26);
            menuIgraPrikazi.Text = "Prikaži";
            menuIgraPrikazi.Click += menuIgraPrikazi_Click;
            // 
            // menuIgraDodaj
            // 
            menuIgraDodaj.Name = "menuIgraDodaj";
            menuIgraDodaj.Size = new Size(151, 26);
            menuIgraDodaj.Text = "Dodaj";
            menuIgraDodaj.Click += menuIgraDodaj_Click;
            // 
            // menuIgraUpravljaj
            // 
            menuIgraUpravljaj.Name = "menuIgraUpravljaj";
            menuIgraUpravljaj.Size = new Size(151, 26);
            menuIgraUpravljaj.Text = "Upravljaj";
            menuIgraUpravljaj.Click += menuIgraUpravljaj_Click;
            // 
            // turnirToolStripMenuItem1
            // 
            turnirToolStripMenuItem1.DropDownItems.AddRange(new ToolStripItem[] { menuDodajTurnir, menuPrikaziTurnir });
            turnirToolStripMenuItem1.Name = "turnirToolStripMenuItem1";
            turnirToolStripMenuItem1.Size = new Size(61, 24);
            turnirToolStripMenuItem1.Text = "Turnir";
            // 
            // menuDodajTurnir
            // 
            menuDodajTurnir.Name = "menuDodajTurnir";
            menuDodajTurnir.Size = new Size(135, 26);
            menuDodajTurnir.Text = "Dodaj";
            menuDodajTurnir.Click += menuDodajTurnir_Click;
            // 
            // menuPrikaziTurnir
            // 
            menuPrikaziTurnir.Name = "menuPrikaziTurnir";
            menuPrikaziTurnir.Size = new Size(135, 26);
            menuPrikaziTurnir.Text = "Prikaži";
            menuPrikaziTurnir.Click += menuPrikaziTurnir_Click;
            // 
            // članToolStripMenuItem
            // 
            članToolStripMenuItem.DropDownItems.AddRange(new ToolStripItem[] { menuClanDodaj, menuClanPrikazi });
            članToolStripMenuItem.Name = "članToolStripMenuItem";
            članToolStripMenuItem.Size = new Size(52, 24);
            članToolStripMenuItem.Text = "Član";
            // 
            // menuClanDodaj
            // 
            menuClanDodaj.Name = "menuClanDodaj";
            menuClanDodaj.Size = new Size(135, 26);
            menuClanDodaj.Text = "Dodaj";
            menuClanDodaj.Click += dodajToolStripMenuItem_Click;
            // 
            // menuClanPrikazi
            // 
            menuClanPrikazi.Name = "menuClanPrikazi";
            menuClanPrikazi.Size = new Size(135, 26);
            menuClanPrikazi.Text = "Prikaži";
            menuClanPrikazi.Click += prikažiToolStripMenuItem_Click;
            // 
            // menuUcesce
            // 
            menuUcesce.DropDownItems.AddRange(new ToolStripItem[] { menuUcescePrikaziIgraci, menuUcescePrikaziModerator });
            menuUcesce.Name = "menuUcesce";
            menuUcesce.Size = new Size(69, 24);
            menuUcesce.Text = "Učešće";
            // 
            // menuUcescePrikaziIgraci
            // 
            menuUcescePrikaziIgraci.Name = "menuUcescePrikaziIgraci";
            menuUcescePrikaziIgraci.Size = new Size(135, 26);
            menuUcescePrikaziIgraci.Text = "Prikaži";
            menuUcescePrikaziIgraci.Click += prikažiToolStripMenuItem1_Click;
            // 
            // menuUcescePrikaziModerator
            // 
            menuUcescePrikaziModerator.Name = "menuUcescePrikaziModerator";
            menuUcescePrikaziModerator.Size = new Size(135, 26);
            menuUcescePrikaziModerator.Text = "Prikaži";
            menuUcescePrikaziModerator.Click += prikažiModeratorToolStripMenuItem_Click;
            // 
            // menuStatistika
            // 
            menuStatistika.Name = "menuStatistika";
            menuStatistika.Size = new Size(83, 24);
            menuStatistika.Text = "Statistika";
            menuStatistika.Click += statistikaToolStripMenuItem_Click;
            // 
            // statusStrip1
            // 
            statusStrip1.ImageScalingSize = new Size(20, 20);
            statusStrip1.Items.AddRange(new ToolStripItem[] { lblInfo, toolStripStatusLabel1 });
            statusStrip1.Location = new Point(0, 223);
            statusStrip1.Name = "statusStrip1";
            statusStrip1.Size = new Size(697, 26);
            statusStrip1.TabIndex = 1;
            statusStrip1.Text = "statusStrip1";
            // 
            // lblInfo
            // 
            lblInfo.Name = "lblInfo";
            lblInfo.Size = new Size(0, 20);
            // 
            // toolStripStatusLabel1
            // 
            toolStripStatusLabel1.Name = "toolStripStatusLabel1";
            toolStripStatusLabel1.Size = new Size(151, 20);
            toolStripStatusLabel1.Text = "toolStripStatusLabel1";
            // 
            // btnOdlogujSe
            // 
            btnOdlogujSe.Location = new Point(283, 164);
            btnOdlogujSe.Name = "btnOdlogujSe";
            btnOdlogujSe.Size = new Size(122, 40);
            btnOdlogujSe.TabIndex = 2;
            btnOdlogujSe.Text = "Odjavi se";
            btnOdlogujSe.UseVisualStyleBackColor = true;
            btnOdlogujSe.Click += btnOdlogujSe_Click;
            // 
            // GlavnaForma
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(697, 249);
            Controls.Add(btnOdlogujSe);
            Controls.Add(statusStrip1);
            Controls.Add(menuStrip1);
            MainMenuStrip = menuStrip1;
            Name = "GlavnaForma";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "GlavnaForma";
            Load += GlavnaForma_Load;
            menuStrip1.ResumeLayout(false);
            menuStrip1.PerformLayout();
            statusStrip1.ResumeLayout(false);
            statusStrip1.PerformLayout();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private MenuStrip menuStrip1;
        private ToolStripMenuItem igraToolStripMenuItem;
        private ToolStripMenuItem menuIgraDodaj;
        private ToolStripMenuItem turnirToolStripMenuItem1;
        private ToolStripMenuItem članToolStripMenuItem;
        private ToolStripMenuItem menuUcesce;
        private StatusStrip statusStrip1;
        private ToolStripStatusLabel lblInfo;
        private ToolStripStatusLabel toolStripStatusLabel1;
        private ToolStripMenuItem menuIgraPrikazi;
        private ToolStripMenuItem menuIgraUpravljaj;
        private ToolStripMenuItem menuDodajTurnir;
        private ToolStripMenuItem menuPrikaziTurnir;
        private ToolStripMenuItem menuClanDodaj;
        private ToolStripMenuItem menuClanPrikazi;
        private ToolStripMenuItem menuUcescePrikaziIgraci;
        private ToolStripMenuItem menuUcescePrikaziModerator;
        private Button btnOdlogujSe;
        private ToolStripMenuItem menuStatistika;
    }
}