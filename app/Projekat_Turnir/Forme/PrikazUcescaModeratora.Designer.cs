namespace Forme
{
    partial class PrikazUcescaModeratora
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
            btnDetalji = new Button();
            dgvTurniri = new DataGridView();
            txtBrojSertifikata = new TextBox();
            txtIme = new TextBox();
            txtPrezime = new TextBox();
            label3 = new Label();
            label2 = new Label();
            label1 = new Label();
            btnKreirajIzvestaj = new Button();
            ((System.ComponentModel.ISupportInitialize)dgvTurniri).BeginInit();
            SuspendLayout();
            // 
            // btnDetalji
            // 
            btnDetalji.Location = new Point(981, 450);
            btnDetalji.Name = "btnDetalji";
            btnDetalji.Size = new Size(136, 44);
            btnDetalji.TabIndex = 19;
            btnDetalji.Text = "Prikaz detalja";
            btnDetalji.UseVisualStyleBackColor = true;
            btnDetalji.Click += btnDetalji_Click;
            // 
            // dgvTurniri
            // 
            dgvTurniri.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvTurniri.Location = new Point(12, 180);
            dgvTurniri.Name = "dgvTurniri";
            dgvTurniri.RowHeadersWidth = 51;
            dgvTurniri.Size = new Size(1105, 244);
            dgvTurniri.TabIndex = 18;
            // 
            // txtBrojSertifikata
            // 
            txtBrojSertifikata.Location = new Point(665, 32);
            txtBrojSertifikata.Name = "txtBrojSertifikata";
            txtBrojSertifikata.Size = new Size(272, 27);
            txtBrojSertifikata.TabIndex = 17;
            // 
            // txtIme
            // 
            txtIme.Location = new Point(124, 29);
            txtIme.Name = "txtIme";
            txtIme.Size = new Size(295, 27);
            txtIme.TabIndex = 15;
            // 
            // txtPrezime
            // 
            txtPrezime.Location = new Point(124, 84);
            txtPrezime.Name = "txtPrezime";
            txtPrezime.Size = new Size(295, 27);
            txtPrezime.TabIndex = 14;
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(535, 32);
            label3.Name = "label3";
            label3.Size = new Size(108, 20);
            label3.TabIndex = 12;
            label3.Text = "Broj sertifikata:";
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(44, 87);
            label2.Name = "label2";
            label2.Size = new Size(65, 20);
            label2.TabIndex = 11;
            label2.Text = "Prezime:";
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(44, 32);
            label1.Name = "label1";
            label1.Size = new Size(37, 20);
            label1.TabIndex = 10;
            label1.Text = "Ime:";
            // 
            // btnKreirajIzvestaj
            // 
            btnKreirajIzvestaj.Location = new Point(812, 450);
            btnKreirajIzvestaj.Name = "btnKreirajIzvestaj";
            btnKreirajIzvestaj.Size = new Size(136, 44);
            btnKreirajIzvestaj.TabIndex = 20;
            btnKreirajIzvestaj.Text = "Kreiraj izveštaj";
            btnKreirajIzvestaj.UseVisualStyleBackColor = true;
            btnKreirajIzvestaj.Click += btnKreirajIzvestaj_Click;
            // 
            // PrikazUcescaModeratora
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1133, 508);
            Controls.Add(btnKreirajIzvestaj);
            Controls.Add(btnDetalji);
            Controls.Add(dgvTurniri);
            Controls.Add(txtBrojSertifikata);
            Controls.Add(txtIme);
            Controls.Add(txtPrezime);
            Controls.Add(label3);
            Controls.Add(label2);
            Controls.Add(label1);
            Name = "PrikazUcescaModeratora";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "PrikazUcescaModeratora";
            Load += PrikazUcescaModeratora_Load;
            ((System.ComponentModel.ISupportInitialize)dgvTurniri).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Button btnDetalji;
        private DataGridView dgvTurniri;
        private TextBox txtBrojSertifikata;
        private TextBox txtIme;
        private TextBox txtPrezime;
        private Label label3;
        private Label label2;
        private Label label1;
        private Button btnKreirajIzvestaj;
    }
}