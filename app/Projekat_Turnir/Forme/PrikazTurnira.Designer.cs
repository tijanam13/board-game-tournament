namespace Forme
{
    partial class PrikazTurnira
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
            dgvTurniri = new DataGridView();
            btnUpravljaj = new Button();
            label1 = new Label();
            txtPretraga = new TextBox();
            ((System.ComponentModel.ISupportInitialize)dgvTurniri).BeginInit();
            SuspendLayout();
            // 
            // dgvTurniri
            // 
            dgvTurniri.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvTurniri.Location = new Point(89, 94);
            dgvTurniri.Name = "dgvTurniri";
            dgvTurniri.RowHeadersWidth = 51;
            dgvTurniri.Size = new Size(1038, 268);
            dgvTurniri.TabIndex = 0;
            // 
            // btnUpravljaj
            // 
            btnUpravljaj.Location = new Point(575, 384);
            btnUpravljaj.Name = "btnUpravljaj";
            btnUpravljaj.Size = new Size(120, 44);
            btnUpravljaj.TabIndex = 1;
            btnUpravljaj.Text = "Upravljaj";
            btnUpravljaj.UseVisualStyleBackColor = true;
            btnUpravljaj.Click += btnUpravljaj_Click_1;
            // 
            // label1
            // 
            label1.AutoSize = true;
            label1.Location = new Point(89, 40);
            label1.Name = "label1";
            label1.Size = new Size(177, 20);
            label1.TabIndex = 2;
            label1.Text = "Pretraži turnire po nazivu:";
            // 
            // txtPretraga
            // 
            txtPretraga.Location = new Point(272, 37);
            txtPretraga.Name = "txtPretraga";
            txtPretraga.Size = new Size(269, 27);
            txtPretraga.TabIndex = 3;
            txtPretraga.TextChanged += txtPretraga_TextChanged;
            // 
            // PrikazTurnira
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1231, 450);
            Controls.Add(txtPretraga);
            Controls.Add(label1);
            Controls.Add(btnUpravljaj);
            Controls.Add(dgvTurniri);
            Name = "PrikazTurnira";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "PrikazTurnira";
            Load += PrikazTurnira_Load;
            ((System.ComponentModel.ISupportInitialize)dgvTurniri).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private DataGridView dgvTurniri;
        private Button btnUpravljaj;
        private Label label1;
        private TextBox txtPretraga;
    }
}