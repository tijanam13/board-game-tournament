namespace Forme
{
    partial class PrikazClanova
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
            btnUpravljaj = new Button();
            dgvAdministratori = new DataGridView();
            dgvModeratori = new DataGridView();
            dgvIgraci = new DataGridView();
            label1 = new Label();
            label2 = new Label();
            label3 = new Label();
            ((System.ComponentModel.ISupportInitialize)dgvAdministratori).BeginInit();
            ((System.ComponentModel.ISupportInitialize)dgvModeratori).BeginInit();
            ((System.ComponentModel.ISupportInitialize)dgvIgraci).BeginInit();
            SuspendLayout();
            // 
            // btnUpravljaj
            // 
            btnUpravljaj.Location = new Point(889, 580);
            btnUpravljaj.Name = "btnUpravljaj";
            btnUpravljaj.Size = new Size(132, 57);
            btnUpravljaj.TabIndex = 0;
            btnUpravljaj.Text = "Upravljaj";
            btnUpravljaj.UseVisualStyleBackColor = true;
            btnUpravljaj.Click += btnUpravljaj_Click;
            // 
            // dgvAdministratori
            // 
            dgvAdministratori.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvAdministratori.Location = new Point(36, 80);
            dgvAdministratori.Name = "dgvAdministratori";
            dgvAdministratori.RowHeadersWidth = 51;
            dgvAdministratori.Size = new Size(985, 109);
            dgvAdministratori.TabIndex = 1;
            // 
            // dgvModeratori
            // 
            dgvModeratori.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvModeratori.Location = new Point(36, 257);
            dgvModeratori.Name = "dgvModeratori";
            dgvModeratori.RowHeadersWidth = 51;
            dgvModeratori.Size = new Size(985, 109);
            dgvModeratori.TabIndex = 2;
            // 
            // dgvIgraci
            // 
            dgvIgraci.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvIgraci.Location = new Point(36, 441);
            dgvIgraci.Name = "dgvIgraci";
            dgvIgraci.RowHeadersWidth = 51;
            dgvIgraci.Size = new Size(985, 109);
            dgvIgraci.TabIndex = 3;
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(36, 45);
            label1.Name = "label1";
            label1.Size = new Size(104, 20);
            label1.TabIndex = 4;
            label1.Text = "Administratori";
            // 
            // label2
            // 
            label2.AutoSize = true;
            label2.Location = new Point(36, 222);
            label2.Name = "label2";
            label2.Size = new Size(84, 20);
            label2.TabIndex = 5;
            label2.Text = "Moderatori";
            // 
            // label3
            // 
            label3.AutoSize = true;
            label3.Location = new Point(36, 405);
            label3.Name = "label3";
            label3.Size = new Size(46, 20);
            label3.TabIndex = 6;
            label3.Text = "Igrači";
            // 
            // PrikazClanova
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1059, 649);
            Controls.Add(label3);
            Controls.Add(label2);
            Controls.Add(label1);
            Controls.Add(dgvIgraci);
            Controls.Add(dgvModeratori);
            Controls.Add(dgvAdministratori);
            Controls.Add(btnUpravljaj);
            Name = "PrikazClanova";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "PrikazClanova";
            Load += PrikazClanova_Load;
            ((System.ComponentModel.ISupportInitialize)dgvAdministratori).EndInit();
            ((System.ComponentModel.ISupportInitialize)dgvModeratori).EndInit();
            ((System.ComponentModel.ISupportInitialize)dgvIgraci).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Button btnUpravljaj;
        private DataGridView dgvAdministratori;
        private DataGridView dgvModeratori;
        private DataGridView dgvIgraci;
        private Label label1;
        private Label label2;
        private Label label3;
    }
}