namespace Forme
{
    partial class PrikazIgara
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
            dgvIgre = new DataGridView();
            ((System.ComponentModel.ISupportInitialize)dgvIgre).BeginInit();
            SuspendLayout();
            // 
            // dgvIgre
            // 
            dgvIgre.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dgvIgre.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvIgre.Location = new Point(62, 89);
            dgvIgre.Name = "dgvIgre";
            dgvIgre.RowHeadersWidth = 51;
            dgvIgre.Size = new Size(968, 230);
            dgvIgre.TabIndex = 0;
            // 
            // PrikazIgara
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1090, 450);
            Controls.Add(dgvIgre);
            Name = "PrikazIgara";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "PrikazIgara";
            Load += PrikazIgara_Load;
            ((System.ComponentModel.ISupportInitialize)dgvIgre).EndInit();
            ResumeLayout(false);
        }

        #endregion

        private DataGridView dgvIgre;
    }
}