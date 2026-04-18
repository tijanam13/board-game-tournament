namespace Forme
{
    partial class PrikazUcescaIgraca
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
            txtPrezime = new TextBox();
            txtIme = new TextBox();
            txtUkupniPoeni = new TextBox();
            txtRang = new TextBox();
            dgvUcesca = new DataGridView();
            btnDetalji = new Button();
            btnKreirajIzvestaj = new Button();
            ((System.ComponentModel.ISupportInitialize)dgvUcesca).BeginInit();
            SuspendLayout();
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(44, 27);
            label1.Name = "label1";
            label1.Size = new Size(37, 20);
            label1.TabIndex = 0;
            label1.Text = "Ime:";
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(44, 82);
            label2.Name = "label2";
            label2.Size = new Size(65, 20);
            label2.TabIndex = 1;
            label2.Text = "Prezime:";
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(508, 27);
            label3.Name = "label3";
            label3.Size = new Size(46, 20);
            label3.TabIndex = 2;
            label3.Text = "Rang:";
            // 
            // label4
            // 
            label4.AutoSize = true;
            label4.Location = new Point(508, 86);
            label4.Name = "label4";
            label4.Size = new Size(116, 20);
            label4.TabIndex = 3;
            label4.Text = "Ostvareni poeni:";
            // 
            // txtPrezime
            // 
            txtPrezime.Location = new Point(124, 79);
            txtPrezime.Name = "txtPrezime";
            txtPrezime.Size = new Size(295, 27);
            txtPrezime.TabIndex = 4;
            // 
            // txtIme
            // 
            txtIme.Location = new Point(124, 24);
            txtIme.Name = "txtIme";
            txtIme.Size = new Size(295, 27);
            txtIme.TabIndex = 5;
            // 
            // txtUkupniPoeni
            // 
            txtUkupniPoeni.Location = new Point(665, 82);
            txtUkupniPoeni.Name = "txtUkupniPoeni";
            txtUkupniPoeni.Size = new Size(195, 27);
            txtUkupniPoeni.TabIndex = 6;
            // 
            // txtRang
            // 
            txtRang.Location = new Point(665, 27);
            txtRang.Name = "txtRang";
            txtRang.Size = new Size(195, 27);
            txtRang.TabIndex = 7;
            // 
            // dgvUcesca
            // 
            dgvUcesca.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvUcesca.Location = new Point(12, 175);
            dgvUcesca.Name = "dgvUcesca";
            dgvUcesca.RowHeadersWidth = 51;
            dgvUcesca.Size = new Size(1105, 244);
            dgvUcesca.TabIndex = 8;
            // 
            // btnDetalji
            // 
            btnDetalji.Location = new Point(981, 445);
            btnDetalji.Name = "btnDetalji";
            btnDetalji.Size = new Size(136, 44);
            btnDetalji.TabIndex = 9;
            btnDetalji.Text = "Prikaz detalja";
            btnDetalji.UseVisualStyleBackColor = true;
            btnDetalji.Click += btnDetalji_Click;
            // 
            // btnKreirajIzvestaj
            // 
            btnKreirajIzvestaj.Location = new Point(820, 445);
            btnKreirajIzvestaj.Name = "btnKreirajIzvestaj";
            btnKreirajIzvestaj.Size = new Size(136, 44);
            btnKreirajIzvestaj.TabIndex = 10;
            btnKreirajIzvestaj.Text = "Kreiraj izveštaj";
            btnKreirajIzvestaj.UseVisualStyleBackColor = true;
            btnKreirajIzvestaj.Click += btnKreirajIzvestaj_Click_1;
            // 
            // PrikazUcescaIgraca
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1129, 501);
            Controls.Add(btnKreirajIzvestaj);
            Controls.Add(btnDetalji);
            Controls.Add(dgvUcesca);
            Controls.Add(txtRang);
            Controls.Add(txtUkupniPoeni);
            Controls.Add(txtIme);
            Controls.Add(txtPrezime);
            Controls.Add(label4);
            Controls.Add(label3);
            Controls.Add(label2);
            Controls.Add(label1);
            Name = "PrikazUcescaIgraca";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "PrikazUcesca";
            Load += PrikazUcesca_Load;
            ((System.ComponentModel.ISupportInitialize)dgvUcesca).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Label label1;
        private Label label2;
        private Label label3;
        private Label label4;
        private TextBox txtPrezime;
        private TextBox txtIme;
        private TextBox txtUkupniPoeni;
        private TextBox txtRang;
        private DataGridView dgvUcesca;
        private Button btnDetalji;
        private Button btnKreirajIzvestaj;
    }
}