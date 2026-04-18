namespace Forme
{
    partial class StatistikaIgraca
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
            lblNaslov = new Label();
            groupBox1 = new GroupBox();
            lblBrojTurnira = new Label();
            groupBox2 = new GroupBox();
            lblPoeni = new Label();
            groupBox3 = new GroupBox();
            lblPobede = new Label();
            groupBox4 = new GroupBox();
            lblProcenat = new Label();
            groupBox1.SuspendLayout();
            groupBox2.SuspendLayout();
            groupBox3.SuspendLayout();
            groupBox4.SuspendLayout();
            SuspendLayout();
            // 
            // lblNaslov
            // 
            lblNaslov.AutoSize = true;
            lblNaslov.Location = new Point(23, 23);
            lblNaslov.Name = "lblNaslov";
            lblNaslov.Size = new Size(50, 20);
            lblNaslov.TabIndex = 0;
            lblNaslov.Text = "label1";
            // 
            // groupBox1
            // 
            groupBox1.Controls.Add(lblBrojTurnira);
            groupBox1.Location = new Point(23, 78);
            groupBox1.Name = "groupBox1";
            groupBox1.Size = new Size(250, 125);
            groupBox1.TabIndex = 1;
            groupBox1.TabStop = false;
            groupBox1.Text = "Ukupno učešća";
            // 
            // lblBrojTurnira
            // 
            lblBrojTurnira.AutoSize = true;
            lblBrojTurnira.Location = new Point(94, 57);
            lblBrojTurnira.Name = "lblBrojTurnira";
            lblBrojTurnira.Size = new Size(50, 20);
            lblBrojTurnira.TabIndex = 3;
            lblBrojTurnira.Text = "label1";
            // 
            // groupBox2
            // 
            groupBox2.Controls.Add(lblPoeni);
            groupBox2.Location = new Point(442, 78);
            groupBox2.Name = "groupBox2";
            groupBox2.Size = new Size(250, 125);
            groupBox2.TabIndex = 2;
            groupBox2.TabStop = false;
            groupBox2.Text = "Ukupno poena";
            // 
            // lblPoeni
            // 
            lblPoeni.AutoSize = true;
            lblPoeni.Location = new Point(103, 57);
            lblPoeni.Name = "lblPoeni";
            lblPoeni.Size = new Size(50, 20);
            lblPoeni.TabIndex = 5;
            lblPoeni.Text = "label4";
            // 
            // groupBox3
            // 
            groupBox3.Controls.Add(lblPobede);
            groupBox3.Location = new Point(23, 263);
            groupBox3.Name = "groupBox3";
            groupBox3.Size = new Size(250, 125);
            groupBox3.TabIndex = 2;
            groupBox3.TabStop = false;
            groupBox3.Text = "Broj pobeda";
            // 
            // lblPobede
            // 
            lblPobede.AutoSize = true;
            lblPobede.Location = new Point(94, 60);
            lblPobede.Name = "lblPobede";
            lblPobede.Size = new Size(50, 20);
            lblPobede.TabIndex = 4;
            lblPobede.Text = "label2";
            // 
            // groupBox4
            // 
            groupBox4.Controls.Add(lblProcenat);
            groupBox4.Location = new Point(442, 263);
            groupBox4.Name = "groupBox4";
            groupBox4.Size = new Size(250, 125);
            groupBox4.TabIndex = 2;
            groupBox4.TabStop = false;
            groupBox4.Text = "Uspešnost";
            // 
            // lblProcenat
            // 
            lblProcenat.AutoSize = true;
            lblProcenat.Location = new Point(103, 60);
            lblProcenat.Name = "lblProcenat";
            lblProcenat.Size = new Size(50, 20);
            lblProcenat.TabIndex = 4;
            lblProcenat.Text = "label3";
            // 
            // StatistikaIgraca
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(716, 450);
            Controls.Add(groupBox4);
            Controls.Add(groupBox3);
            Controls.Add(groupBox2);
            Controls.Add(groupBox1);
            Controls.Add(lblNaslov);
            Name = "StatistikaIgraca";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "StatistikaIgraca";
            Load += StatistikaIgraca_Load;
            groupBox1.ResumeLayout(false);
            groupBox1.PerformLayout();
            groupBox2.ResumeLayout(false);
            groupBox2.PerformLayout();
            groupBox3.ResumeLayout(false);
            groupBox3.PerformLayout();
            groupBox4.ResumeLayout(false);
            groupBox4.PerformLayout();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Label lblNaslov;
        private GroupBox groupBox1;
        private Label lblBrojTurnira;
        private GroupBox groupBox2;
        private Label lblPoeni;
        private GroupBox groupBox3;
        private Label lblPobede;
        private GroupBox groupBox4;
        private Label lblProcenat;
    }
}