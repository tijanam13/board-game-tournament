using BrokerBazePodataka;
using Domen;
using Forme;
using System;
using System.Data;
using System.Linq;
using System.Reflection.Metadata;
using System.Windows.Forms;
using iText.Kernel.Pdf;
using iText.Layout;
using iText.Layout.Element;
using iText.Layout.Properties;
using iText.Kernel.Font;
using iText.IO.Font.Constants;

namespace Forme

{
    public partial class PrikazUcescaIgraca : Form
    {
        public PrikazUcescaIgraca()
        {
            InitializeComponent();

            if (Sesija.UlogovaniKorisnik != null)
            {
                Sesija.TrenutniIgrac = Broker.Instance.VratiIgraca(Sesija.UlogovaniKorisnik.Clan.Id);
            }

            PopuniPodatke();
        }

        private void PopuniPodatke()
        {
            if (Sesija.TrenutniIgrac == null)
            {
                MessageBox.Show("Samo igrači mogu pristupiti ovom prikazu.");
                this.Close();
                return;
            }

            Igrac igrac = Sesija.TrenutniIgrac;

            txtIme.Text = igrac.Clan.Ime;
            txtPrezime.Text = igrac.Clan.Prezime;

            txtRang.Text = igrac.Rang.ToString();
            txtUkupniPoeni.Text = igrac.OstvareniPoeni.ToString("N2");

            txtIme.ReadOnly = txtPrezime.ReadOnly = txtRang.ReadOnly = txtUkupniPoeni.ReadOnly = true;

            OsveziTabelu();
        }

        private void OsveziTabelu()
        {
            if (Sesija.TrenutniIgrac.ListaTurnira == null) return;

            dgvUcesca.DataSource = Sesija.TrenutniIgrac.ListaTurnira.Select(u => new
            {
                Turnir = u.Turnir?.Naziv,
                Datum = u.Turnir?.DatumOdrzavanja.ToString("dd.MM.yyyy"),
                Igra = u.Turnir?.Igra?.Naziv,
                OsvojeniPoeni = u.UkupanBrojPoena,
                Plasman = u.Plasman.ToString()
            }).ToList();

            if (dgvUcesca.Columns.Count > 0)
            {
                dgvUcesca.Columns["OsvojeniPoeni"].HeaderText = "Ukupno poena";
                dgvUcesca.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            }
        }



        private void PrikazUcesca_Load(object sender, EventArgs e)
        {

        }

        private void btnDetalji_Click(object sender, EventArgs e)
        {

            if (dgvUcesca.CurrentRow == null)
            {
                MessageBox.Show("Selektujte turnir za pregled partija.");
                return;
            }

            int index = dgvUcesca.CurrentRow.Index;
            Turnir selektovaniTurnir = Sesija.TrenutniIgrac.ListaTurnira[index].Turnir;

            PrikazDetaljaUcesca frm = new PrikazDetaljaUcesca(selektovaniTurnir);
            frm.ShowDialog();
        }


        private void btnKreirajIzvestaj_Click_1(object sender, EventArgs e)
        {


            if (Sesija.TrenutniIgrac == null) return;

            SaveFileDialog sfd = new SaveFileDialog();
            sfd.Filter = "PDF dokument|*.pdf";
            sfd.FileName = $"Izveštaj_Učešća_Igrač-{Sesija.TrenutniIgrac.Clan.Ime}_{Sesija.TrenutniIgrac.Clan.Prezime}.pdf";

            if (sfd.ShowDialog() == DialogResult.OK)
            {
                try
                {
                    string fontDir = Environment.GetFolderPath(Environment.SpecialFolder.Fonts);
                    string arialPath = Path.Combine(fontDir, "arial.ttf");
                    string arialBoldPath = Path.Combine(fontDir, "arialbd.ttf");
                    string arialItalicPath = Path.Combine(fontDir, "ariali.ttf");

                    PdfFont fontRegular, fontBold, fontItalic;

                    if (File.Exists(arialPath))
                    {
                        fontRegular = PdfFontFactory.CreateFont(arialPath, iText.IO.Font.PdfEncodings.IDENTITY_H);
                        fontBold = PdfFontFactory.CreateFont(arialBoldPath, iText.IO.Font.PdfEncodings.IDENTITY_H);
                        fontItalic = PdfFontFactory.CreateFont(arialItalicPath, iText.IO.Font.PdfEncodings.IDENTITY_H);
                    }
                    else
                    {
                        fontRegular = PdfFontFactory.CreateFont(iText.IO.Font.Constants.StandardFonts.HELVETICA);
                        fontBold = PdfFontFactory.CreateFont(iText.IO.Font.Constants.StandardFonts.HELVETICA_BOLD);
                        fontItalic = PdfFontFactory.CreateFont(iText.IO.Font.Constants.StandardFonts.HELVETICA_OBLIQUE);
                    }

                    using (PdfWriter writer = new PdfWriter(sfd.FileName))
                    using (PdfDocument pdf = new PdfDocument(writer))
                    using (iText.Layout.Document document = new iText.Layout.Document(pdf))
                    {
                        document.SetFont(fontRegular);

                        document.Add(new Paragraph("IZVEŠTAJ O UČEŠĆIMA")
                            .SetFontSize(18).SetFont(fontBold)
                            .SetTextAlignment(iText.Layout.Properties.TextAlignment.CENTER));

                        document.Add(new Paragraph("\n"));

                        string ime = Sesija.TrenutniIgrac.Clan.Ime ?? "";
                        string prezime = Sesija.TrenutniIgrac.Clan.Prezime ?? "";
                        document.Add(new Paragraph($"Igrač: {ime} {prezime}"));
                        document.Add(new Paragraph($"Rang: {Sesija.TrenutniIgrac.Rang} | Ukupno poena: {Sesija.TrenutniIgrac.OstvareniPoeni:N2}"));

                        document.Add(new Paragraph("\nLista učešća:").SetFont(fontBold));

                        Table table = new Table(5).UseAllAvailableWidth();
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Naziv turnira").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Datum").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Igra").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Poeni").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Plasman").SetFont(fontBold)));

                        foreach (var u in Sesija.TrenutniIgrac.ListaTurnira)
                        {
                            table.AddCell(u.Turnir?.Naziv ?? "N/A");
                            table.AddCell(u.Turnir?.DatumOdrzavanja.ToString("dd.MM.yyyy") ?? "");
                            table.AddCell(u.Turnir?.Igra?.Naziv ?? "");
                            table.AddCell(u.UkupanBrojPoena.ToString("N2"));
                            table.AddCell(u.Plasman.ToString());
                        }

                        document.Add(table);

                        document.Add(new Paragraph($"\nGenerisano: {DateTime.Now:dd.MM.yyyy HH:mm}")
                            .SetFontSize(8).SetFont(fontItalic)
                            .SetTextAlignment(iText.Layout.Properties.TextAlignment.RIGHT));
                    }

                    MessageBox.Show("Izveštaj je uspešno kreiran!", "Uspeh", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                catch (IOException ex)
                {
                    MessageBox.Show("Greška: Fajl je verovatno otvoren u drugom programu. Zatvorite PDF čitač i probajte ponovo.", "Fajl zauzet", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Došlo je do greške: " + ex.Message, "Greška", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

    }
}
