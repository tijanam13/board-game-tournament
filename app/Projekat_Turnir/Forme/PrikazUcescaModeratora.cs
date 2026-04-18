using BrokerBazePodataka;
using Domen;
using iText.Kernel.Font;
using iText.Kernel.Pdf;
using iText.Layout.Element;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Windows.Forms;

namespace Forme
{
    public partial class PrikazUcescaModeratora : Form
    {
        public PrikazUcescaModeratora()
        {
            InitializeComponent();

            if (Sesija.UlogovaniKorisnik != null)
            {
                int clanId = Sesija.UlogovaniKorisnik.Clan.Id;

                Sesija.TrenutniModerator = Broker.Instance.VratiModeratora(clanId);
                Sesija.ModerisaniTurniri = Broker.Instance.VratiTurnireModeratora(clanId);
            }

            PopuniPodatke();
        }

        private void PopuniPodatke()
        {
            if (Sesija.TrenutniModerator == null)
            {
                MessageBox.Show("Samo moderatori mogu pristupiti ovom prikazu.");
                this.Close();
                return;
            }

            txtIme.Text = Sesija.TrenutniModerator.Clan.Ime;
            txtPrezime.Text = Sesija.TrenutniModerator.Clan.Prezime;
            txtBrojSertifikata.Text = Sesija.TrenutniModerator.BrojSertifikata;

            txtIme.ReadOnly = true;
            txtPrezime.ReadOnly = true;
            txtBrojSertifikata.ReadOnly = true;

            OsveziTabelu();
        }

        private void OsveziTabelu()
        {
            if (Sesija.ModerisaniTurniri == null || Sesija.ModerisaniTurniri.Count == 0)
            {
                dgvTurniri.DataSource = null;
                return;
            }

            dgvTurniri.DataSource = Sesija.ModerisaniTurniri.Select(t => new
            {
                NazivTurnira = t.Naziv,
                Datum = t.DatumOdrzavanja.ToString("dd.MM.yyyy"),
                Igra = t.Igra?.Naziv,
                NagradniFond = t.NagradniFond.ToString("N2") + " €"
            }).ToList();

            SrediIzgledTabele();
        }

        private void SrediIzgledTabele()
        {
            if (dgvTurniri.Columns.Count > 0)
            {
                dgvTurniri.Columns["NazivTurnira"].HeaderText = "Naziv turnira";
                dgvTurniri.Columns["Datum"].HeaderText = "Datum održavanja";
                dgvTurniri.Columns["Igra"].HeaderText = "Igra";
                dgvTurniri.Columns["NagradniFond"].HeaderText = "Nagradni fond";

                dgvTurniri.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
                dgvTurniri.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
                dgvTurniri.MultiSelect = false;
                dgvTurniri.ReadOnly = true;
                dgvTurniri.AllowUserToAddRows = false;
            }
        }



        private void PrikazUcescaModeratora_Load(object sender, EventArgs e)
        {
        }

        private void btnDetalji_Click(object sender, EventArgs e)
        {

            if (dgvTurniri.CurrentRow == null)
            {
                MessageBox.Show("Molimo selektujte turnir iz tabele.");
                return;
            }

            int index = dgvTurniri.CurrentRow.Index;

            Turnir selektovaniTurnir = Sesija.ModerisaniTurniri[index];

            PrikazDetaljaUcesca frm = new PrikazDetaljaUcesca(selektovaniTurnir);
            frm.ShowDialog();
        }

        private void btnKreirajIzvestaj_Click(object sender, EventArgs e)
        {

            if (Sesija.TrenutniModerator == null || Sesija.ModerisaniTurniri == null)
            {
                MessageBox.Show("Nema podataka za kreiranje izveštaja.");
                return;
            }

            SaveFileDialog sfd = new SaveFileDialog();
            sfd.Filter = "PDF dokument|*.pdf";
            sfd.FileName = $"Izveštaj_Učešća_Moderator-{Sesija.TrenutniModerator.Clan.Ime}_{Sesija.TrenutniModerator.Clan.Prezime}.pdf";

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

                        document.Add(new Paragraph($"Moderator: {Sesija.TrenutniModerator.Clan.Ime} {Sesija.TrenutniModerator.Clan.Prezime}")
                            .SetFontSize(12));
                        document.Add(new Paragraph($"Broj sertifikata: {Sesija.TrenutniModerator.BrojSertifikata}")
                            .SetFontSize(12));

                        document.Add(new Paragraph("\nLista turnira kojima je korisnik moderirao:").SetFont(fontBold));

                        Table table = new Table(4).UseAllAvailableWidth();

                        table.AddHeaderCell(new Cell().Add(new Paragraph("Naziv turnira").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Datum održavanja").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Igra").SetFont(fontBold)));
                        table.AddHeaderCell(new Cell().Add(new Paragraph("Nagradni fond").SetFont(fontBold)));

                        foreach (var t in Sesija.ModerisaniTurniri)
                        {
                            table.AddCell(t.Naziv ?? "/");
                            table.AddCell(t.DatumOdrzavanja.ToString("dd.MM.yyyy"));
                            table.AddCell(t.Igra?.Naziv ?? "/");
                            table.AddCell(t.NagradniFond.ToString("N2") + " €");
                        }

                        document.Add(table);

                        document.Add(new Paragraph($"\nIzveštaj generisan dana: {DateTime.Now:dd.MM.yyyy HH:mm}")
                            .SetFontSize(8).SetFont(fontItalic)
                            .SetTextAlignment(iText.Layout.Properties.TextAlignment.RIGHT));
                    }

                    MessageBox.Show($"Izveštaj je uspešno kreiran!",
                        "Uspeh", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                catch (IOException)
                {
                    MessageBox.Show("Greška: PDF fajl je otvoren u drugom programu. Zatvorite ga pa pokušajte ponovo.");
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Došlo je do greške: " + ex.Message);
                }
            }
        }

    }

}