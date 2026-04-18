using Domen;
using Microsoft.Data.SqlClient;
using System;
using System.Data;

namespace BrokerBazePodataka
{
    public class Broker
    {
        DbConnection connection;

        private static Broker instance;

        private Broker()
        {
            connection = new DbConnection();
        }

        public static Broker Instance
        {
            get
            {
                if (instance == null)
                    instance = new Broker();
                return instance;
            }
        }

        public Korisnik ProveriKorisnika(string username, string password)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.PRIJAVA_KORISNIKA";
                command.Parameters.AddWithValue("@Username", username);
                command.Parameters.AddWithValue("@Password", password);

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        return new Korisnik
                        {
                            KorisnickoIme = reader["Korisnicko_ime"].ToString(),
                            Uloga = (Uloga)Enum.Parse(typeof(Uloga), reader["Uloga"].ToString()),
                            Clan = new Clan
                            {
                                Id = (int)reader["Id_clana"],
                                Ime = reader["Ime"].ToString(),
                                Prezime = reader["Prezime"].ToString()
                            }
                        };
                    }
                }
                return null;
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri prijavi: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void RegistrujNovogClana(string ime, string prezime, string brojTelefona,
                                         string username, string password, Uloga uloga,
                                         string specificniPodatak)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.CLAN_REGISTRACIJA";
                command.Parameters.AddWithValue("@Ime", ime);
                command.Parameters.AddWithValue("@Prezime", prezime);
                command.Parameters.AddWithValue("@BrojTelefona", brojTelefona);
                command.Parameters.AddWithValue("@User", username);
                command.Parameters.AddWithValue("@Pass", password);
                command.Parameters.AddWithValue("@Uloga", uloga.ToString());
                command.Parameters.AddWithValue("@SpecificniPodatak",
                    string.IsNullOrEmpty(specificniPodatak) ? (object)DBNull.Value : specificniPodatak);
                command.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void SacuvajIgru(Igra igra)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.IGRA_SACUVAJ";
                command.Parameters.AddWithValue("@Naziv", igra.Naziv);
                command.Parameters.AddWithValue("@Kategorija", igra.Kategorija);
                command.Parameters.AddWithValue("@IdOsnovne",
                    igra.OsnovnaIgra != null ? (object)igra.OsnovnaIgra.Id : DBNull.Value);
                command.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public List<Igra> VratiSveIgre()
        {
            List<Igra> lista = new List<Igra>();
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandText = "SELECT Id, Naziv, Kategorija FROM api_win.VW_IGRE";
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        lista.Add(new Igra
                        {
                            Id = (int)reader["Id"],
                            Naziv = reader["Naziv"].ToString(),
                            Kategorija = reader["Kategorija"].ToString()
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju kataloga igara: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public DataTable VratiSveIgreZaPrikaz()
        {
            DataTable tabela = new DataTable();
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandText = "SELECT * FROM api_win.VW_SVE_IGRE_TABELA";
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    adapter.Fill(tabela);
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri dobavljanju liste igara: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return tabela;
        }

        public void IzmeniIgru(Igra i)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.IGRA_IZMENI";
                command.Parameters.AddWithValue("@Id", i.Id);
                command.Parameters.AddWithValue("@Naziv", i.Naziv);
                command.Parameters.AddWithValue("@Kategorija", i.Kategorija);
                command.Parameters.AddWithValue("@IdOsnovne", i.OsnovnaIgra?.Id ?? (object)DBNull.Value);
                command.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void ObrisiIgru(int id)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.IGRA_OBRISI";
                command.Parameters.AddWithValue("@Id", id);
                command.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void SacuvajKompletanTurnir(Turnir t)
        {
            try
            {
                connection.OpenConnection();

                SqlCommand cmdTurnir = connection.CreateCommand();
                cmdTurnir.CommandType = CommandType.StoredProcedure;
                cmdTurnir.CommandText = "api_win.TURNIR_ZAPOCNI";
                cmdTurnir.Parameters.AddWithValue("@Naziv", t.Naziv);
                cmdTurnir.Parameters.AddWithValue("@NagradniFond", t.NagradniFond);
                cmdTurnir.Parameters.AddWithValue("@Datum", t.DatumOdrzavanja);
                cmdTurnir.Parameters.AddWithValue("@IdIgre", t.Igra.Id);
                cmdTurnir.Parameters.AddWithValue("@IdModeratora", t.Moderator.Clan.Id);
                SqlParameter outId = new SqlParameter("@NoviId", SqlDbType.Int)
                { Direction = ParameterDirection.Output };
                cmdTurnir.Parameters.Add(outId);
                cmdTurnir.ExecuteNonQuery();
                int turnirId = (int)outId.Value;

                decimal ukupno1 = 0, ukupno2 = 0;
                int id1 = t.ListaPartija[0].Igrac1.Clan.Id;
                int id2 = t.ListaPartija[0].Igrac2.Clan.Id;
                int rb = 1;

                foreach (Partija p in t.ListaPartija)
                {
                    ukupno1 += p.PoeniIgrac1;
                    ukupno2 += p.PoeniIgrac2;

                    SqlCommand cmdP = connection.CreateCommand();
                    cmdP.CommandType = CommandType.StoredProcedure;
                    cmdP.CommandText = "api_win.TURNIR_DODAJ_PARTIJU";
                    cmdP.Parameters.AddWithValue("@IdTurnira", turnirId);
                    cmdP.Parameters.AddWithValue("@RedniBroj", rb++);
                    cmdP.Parameters.AddWithValue("@Trajanje", p.Trajanje);
                    cmdP.Parameters.AddWithValue("@IdIgraca1", p.Igrac1.Clan.Id);
                    cmdP.Parameters.AddWithValue("@IdIgraca2", p.Igrac2.Clan.Id);
                    cmdP.Parameters.AddWithValue("@Poeni1", p.PoeniIgrac1);
                    cmdP.Parameters.AddWithValue("@Poeni2", p.PoeniIgrac2);
                    cmdP.ExecuteNonQuery();
                }

                SqlCommand cmdUcesce = connection.CreateCommand();
                cmdUcesce.CommandType = CommandType.StoredProcedure;
                cmdUcesce.CommandText = "api_win.TURNIR_EVIDENTIRAJ_UCESCE";
                cmdUcesce.Parameters.AddWithValue("@IdTurnira", turnirId);
                cmdUcesce.Parameters.AddWithValue("@IdIgraca1", id1);
                cmdUcesce.Parameters.AddWithValue("@Ukupno1", ukupno1);
                cmdUcesce.Parameters.AddWithValue("@IdIgraca2", id2);
                cmdUcesce.Parameters.AddWithValue("@Ukupno2", ukupno2);
                cmdUcesce.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public List<Igrac> VratiSveIgrace()
        {
            List<Igrac> lista = new List<Igrac>();
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandText = "SELECT Id, Ime, Prezime, Rang FROM api_win.VW_IGRACI_LISTA";
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        lista.Add(new Igrac
                        {
                            Clan = new Clan
                            {
                                Id = (int)reader["Id"],
                                Ime = reader["Ime"].ToString(),
                                Prezime = reader["Prezime"].ToString()
                            },
                            Rang = (Rang)Enum.Parse(typeof(Rang), reader["Rang"].ToString())
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju liste igrača: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public List<Moderator> VratiSveModeratore()
        {
            List<Moderator> lista = new List<Moderator>();
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandText =
                    "SELECT Id, Ime, Prezime, Broj_sertifikata FROM api_win.VW_MODERATORI_LISTA";
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        lista.Add(new Moderator
                        {
                            Clan = new Clan
                            {
                                Id = (int)reader["Id"],
                                Ime = reader["Ime"].ToString(),
                                Prezime = reader["Prezime"].ToString()
                            },
                            BrojSertifikata = reader["Broj_sertifikata"].ToString()
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju liste moderatora: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public List<Turnir> VratiSveTurnire()
        {
            List<Turnir> lista = new List<Turnir>();
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandText = "SELECT * FROM api_win.VW_TURNIRI_PRIKAZ";
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        lista.Add(new Turnir
                        {
                            Id = (int)reader["Id"],
                            Naziv = reader["Naziv"].ToString(),
                            NagradniFond = (decimal)reader["Nagradni_fond"],
                            DatumOdrzavanja = (DateTime)reader["Datum_odrzavanja"],
                            Igra = new Igra
                            {
                                Id = (int)reader["IgraId"],
                                Naziv = reader["IgraNaziv"].ToString()
                            },
                            Moderator = new Moderator
                            {
                                Clan = new Clan
                                {
                                    Id = (int)reader["ModId"],
                                    Ime = reader["Ime"].ToString(),
                                    Prezime = reader["Prezime"].ToString()
                                },
                                BrojSertifikata = reader["Broj_sertifikata"].ToString()
                            }
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju liste turnira: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public void IzmeniKompletanTurnir(Turnir t)
        {
            try
            {
                connection.OpenConnection();

                SqlCommand cmdZapocni = connection.CreateCommand();
                cmdZapocni.CommandType = CommandType.StoredProcedure;
                cmdZapocni.CommandText = "api_win.TURNIR_IZMENI_ZAPOCNI";
                cmdZapocni.Parameters.AddWithValue("@Id", t.Id);
                cmdZapocni.Parameters.AddWithValue("@Naziv", t.Naziv);
                cmdZapocni.Parameters.AddWithValue("@NagradniFond", t.NagradniFond);
                cmdZapocni.Parameters.AddWithValue("@Datum", t.DatumOdrzavanja);
                cmdZapocni.Parameters.AddWithValue("@IdIgre", t.Igra.Id);
                cmdZapocni.Parameters.AddWithValue("@IdMod", t.Moderator.Clan.Id);
                cmdZapocni.ExecuteNonQuery();

                decimal ukupno1 = 0, ukupno2 = 0;
                int id1 = t.ListaPartija[0].Igrac1.Clan.Id;
                int id2 = t.ListaPartija[0].Igrac2.Clan.Id;
                int rb = 1;

                foreach (Partija p in t.ListaPartija)
                {
                    ukupno1 += p.PoeniIgrac1;
                    ukupno2 += p.PoeniIgrac2;

                    SqlCommand cmdP = connection.CreateCommand();
                    cmdP.CommandType = CommandType.StoredProcedure;
                    cmdP.CommandText = "api_win.TURNIR_DODAJ_PARTIJU";
                    cmdP.Parameters.AddWithValue("@IdTurnira", t.Id);
                    cmdP.Parameters.AddWithValue("@RedniBroj", rb++);
                    cmdP.Parameters.AddWithValue("@Trajanje", p.Trajanje);
                    cmdP.Parameters.AddWithValue("@IdIgraca1", p.Igrac1.Clan.Id);
                    cmdP.Parameters.AddWithValue("@IdIgraca2", p.Igrac2.Clan.Id);
                    cmdP.Parameters.AddWithValue("@Poeni1", p.PoeniIgrac1);
                    cmdP.Parameters.AddWithValue("@Poeni2", p.PoeniIgrac2);
                    cmdP.ExecuteNonQuery();
                }

                SqlCommand cmdUcesce = connection.CreateCommand();
                cmdUcesce.CommandType = CommandType.StoredProcedure;
                cmdUcesce.CommandText = "api_win.TURNIR_EVIDENTIRAJ_UCESCE";
                cmdUcesce.Parameters.AddWithValue("@IdTurnira", t.Id);
                cmdUcesce.Parameters.AddWithValue("@IdIgraca1", id1);
                cmdUcesce.Parameters.AddWithValue("@Ukupno1", ukupno1);
                cmdUcesce.Parameters.AddWithValue("@IdIgraca2", id2);
                cmdUcesce.Parameters.AddWithValue("@Ukupno2", ukupno2);
                cmdUcesce.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void ObrisiTurnir(int id)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.TURNIR_OBRISI";
                command.Parameters.AddWithValue("@Id", id);
                command.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public Turnir VratiTurnirSaPartijama(int idTurnira)
        {
            Turnir turnir = null;
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.TURNIR_VRATI_DETALJE";
                command.Parameters.AddWithValue("@IdTurnira", idTurnira);

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        string modPunoIme = reader["Moderator"].ToString();
                        string[] delovi = modPunoIme.Split(' ');
                        string modIme = delovi.Length > 0 ? delovi[0] : modPunoIme;
                        string modPrezime = delovi.Length > 1
                            ? string.Join(" ", delovi, 1, delovi.Length - 1)
                            : "";

                        turnir = new Turnir
                        {
                            Id = (int)reader["Id"],
                            Naziv = reader["Naziv"].ToString(),
                            NagradniFond = (decimal)reader["NagradniFond"],
                            DatumOdrzavanja = (DateTime)reader["DatumOdrzavanja"],
                            Igra = new Igra
                            {
                                Id = (int)reader["IdIgre"],
                                Naziv = reader["NazivIgre"].ToString()
                            },
                            Moderator = new Moderator
                            {
                                Clan = new Clan
                                {
                                    Id = (int)reader["IdModeratora"],
                                    Ime = modIme,
                                    Prezime = modPrezime
                                }
                            },
                            ListaPartija = new List<Partija>()
                        };
                    }

                    if (reader.NextResult())
                    {
                        while (reader.Read())
                        {
                            string punoIme1 = reader["ImeIgraca1"].ToString();
                            string punoIme2 = reader["ImeIgraca2"].ToString();
                            string[] d1 = punoIme1.Split(' ');
                            string[] d2 = punoIme2.Split(' ');
                            turnir.ListaPartija.Add(new Partija
                            {
                                RedniBroj = (int)reader["Redni_broj"],
                                Trajanje = (decimal)reader["Trajanje"],
                                PoeniIgrac1 = (decimal)reader["Poeni_igrac1"],
                                PoeniIgrac2 = (decimal)reader["Poeni_igrac2"],
                                Igrac1 = new Igrac
                                {
                                    Clan = new Clan
                                    {
                                        Id = (int)reader["Igrac1"],
                                        Ime = d1.Length > 0 ? d1[0] : punoIme1,
                                        Prezime = d1.Length > 1 ? string.Join(" ", d1, 1, d1.Length - 1) : ""
                                    }
                                },
                                Igrac2 = new Igrac
                                {
                                    Clan = new Clan
                                    {
                                        Id = (int)reader["Igrac2"],
                                        Ime = d2.Length > 0 ? d2[0] : punoIme2,
                                        Prezime = d2.Length > 1 ? string.Join(" ", d2, 1, d2.Length - 1) : ""
                                    }
                                }
                            });
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return turnir;
        }

        public void SacuvajSveobuhvatnoClana(string ime, string prezime, string telefon,
                                              DateTime datum, Uloga uloga, string specPodatak,
                                              string user, string pass)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.CLAN_DODAJ_KOMPLETNO";
                cmd.Parameters.AddWithValue("@Ime", ime);
                cmd.Parameters.AddWithValue("@Prezime", prezime);
                cmd.Parameters.AddWithValue("@Telefon", telefon);
                cmd.Parameters.AddWithValue("@Datum", datum);
                cmd.Parameters.AddWithValue("@Uloga", uloga.ToString());
                cmd.Parameters.AddWithValue("@Spec", specPodatak);
                cmd.Parameters.AddWithValue("@User", string.IsNullOrEmpty(user) ? (object)DBNull.Value : user);
                cmd.Parameters.AddWithValue("@Pass", string.IsNullOrEmpty(pass) ? (object)DBNull.Value : pass);
                cmd.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public List<AdminPrikaz> VratiAdmineZaPrikaz()
        {
            List<AdminPrikaz> lista = new List<AdminPrikaz>();
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.ADMIN_VRATI_LISTU";
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        Administrator adm = new Administrator
                        {
                            Clan = new Clan
                            {
                                Id = (int)r["Id"],
                                Ime = r["Ime"].ToString(),
                                Prezime = r["Prezime"].ToString(),
                                BrojTelefona = r["BrojTelefona"].ToString()
                            },
                            BrojUgovora = r["BrojUgovora"].ToString()
                        };
                        lista.Add(new AdminPrikaz
                        {
                            Id = adm.Clan.Id,
                            ImePrezime = adm.Clan.Ime + " " + adm.Clan.Prezime,
                            BrojUgovora = adm.BrojUgovora,
                            KorisnickoIme = r["KorisnickoIme"].ToString(),
                            OriginalniObjekat = adm
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju liste administratora: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public List<ModeratorPrikaz> VratiModeratoreZaPrikaz()
        {
            List<ModeratorPrikaz> lista = new List<ModeratorPrikaz>();
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.MODERATOR_VRATI_LISTU";
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        Moderator mod = new Moderator
                        {
                            Clan = new Clan
                            {
                                Id = (int)r["Id"],
                                Ime = r["Ime"].ToString(),
                                Prezime = r["Prezime"].ToString(),
                                BrojTelefona = r["BrojTelefona"].ToString()
                            },
                            BrojSertifikata = r["BrojSertifikata"].ToString()
                        };
                        lista.Add(new ModeratorPrikaz
                        {
                            Id = mod.Clan.Id,
                            ImePrezime = mod.Clan.Ime + " " + mod.Clan.Prezime,
                            BrojSertifikata = mod.BrojSertifikata,
                            KorisnickoIme = r["KorisnickoIme"].ToString(),
                            OriginalniObjekat = mod
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju baze moderatora: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public List<IgracPrikaz> VratiIgraceZaPrikaz()
        {
            List<IgracPrikaz> lista = new List<IgracPrikaz>();
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.IGRAC_VRATI_LISTU";
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        Igrac igr = new Igrac
                        {
                            Clan = new Clan
                            {
                                Id = (int)r["Id"],
                                Ime = r["Ime"].ToString(),
                                Prezime = r["Prezime"].ToString(),
                                BrojTelefona = r["BrojTelefona"].ToString()
                            },
                            Rang = (Rang)Enum.Parse(typeof(Rang), r["Rang"].ToString()),
                            OstvareniPoeni = (decimal)r["Poeni"]
                        };
                        lista.Add(new IgracPrikaz
                        {
                            Id = igr.Clan.Id,
                            ImePrezime = igr.Clan.Ime + " " + igr.Clan.Prezime,
                            Rang = igr.Rang,
                            OstvareniPoeni = igr.OstvareniPoeni,
                            KorisnickoIme = r["KorisnickoIme"].ToString(),
                            OriginalniObjekat = igr
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Greška pri učitavanju liste igrača: " + ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public Igrac VratiIgraca(int clanId)
        {
            Igrac igrac = null;
            try
            {
                connection.OpenConnection();
                SqlCommand command = connection.CreateCommand();
                command.CommandType = CommandType.StoredProcedure;
                command.CommandText = "api_win.IGRAC_VRATI_PROFIL";
                command.Parameters.AddWithValue("@IdIgraca", clanId);

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        igrac = new Igrac
                        {
                            Clan = new Clan
                            {
                                Id = (int)reader["Id"],
                                Ime = reader["Ime"].ToString(),
                                Prezime = reader["Prezime"].ToString()
                            },
                            Rang = (Rang)Enum.Parse(typeof(Rang), reader["Rang"].ToString()),
                            OstvareniPoeni = (decimal)reader["Poeni"],
                            ListaTurnira = new List<Ucesce>()
                        };
                    }

                    if (igrac != null && reader.NextResult())
                    {
                        while (reader.Read())
                        {
                            igrac.ListaTurnira.Add(new Ucesce
                            {
                                UkupanBrojPoena = (decimal)reader["PoeniNaTurniru"],
                                Plasman = (Plasman)Enum.Parse(typeof(Plasman), reader["Plasman"].ToString()),
                                Turnir = new Turnir
                                {
                                    Id = (int)reader["IdTurnira"],
                                    Naziv = reader["TurnirNaziv"].ToString(),
                                    DatumOdrzavanja = (DateTime)reader["DatumOdrzavanja"],
                                    Igra = new Igra { Naziv = reader["NazivIgre"].ToString() }
                                }
                            });
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return igrac;
        }

        public Moderator VratiModeratora(int clanId)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.MODERATOR_VRATI_DETALJE";
                cmd.Parameters.AddWithValue("@Id", clanId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        return new Moderator
                        {
                            Clan = new Clan
                            {
                                Id = (int)r["Id"],
                                Ime = r["Ime"].ToString(),
                                Prezime = r["Prezime"].ToString()
                            },
                            BrojSertifikata = r["BrojSertifikata"].ToString()
                        };
                    }
                }
                return null;
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public List<Turnir> VratiTurnireModeratora(int modId)
        {
            List<Turnir> lista = new List<Turnir>();
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.TURNIRI_VRATI_ZA_MODERATORA";
                cmd.Parameters.AddWithValue("@ModId", modId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new Turnir
                        {
                            Id = (int)r["Id"],
                            Naziv = r["Naziv"].ToString(),
                            DatumOdrzavanja = (DateTime)r["DatumOdrzavanja"],
                            NagradniFond = (decimal)r["NagradniFond"],
                            Igra = new Igra { Naziv = r["IgraNaziv"].ToString() }
                        });
                    }
                }
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
            return lista;
        }

        public bool ImaAktivnost(int clanId, Uloga uloga)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.CLAN_PROVERI_AKTIVNOST";
                cmd.Parameters.AddWithValue("@ClanId", clanId);
                cmd.Parameters.AddWithValue("@Uloga", uloga.ToString());
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                        return r["ImaAktivnost"] != DBNull.Value && (bool)r["ImaAktivnost"];
                }
                return false;
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void IzmeniClanaKompletno(int id, string ime, string prez, string tel,
                                          DateTime datum, string user, string pass,
                                          string uloga, string spec)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.CLAN_IZMENI_KOMPLETNO";
                cmd.Parameters.AddWithValue("@IdClana", id);
                cmd.Parameters.AddWithValue("@Ime", ime);
                cmd.Parameters.AddWithValue("@Prezime", prez);
                cmd.Parameters.AddWithValue("@Telefon", tel);
                cmd.Parameters.AddWithValue("@Datum", datum);
                cmd.Parameters.AddWithValue("@KorisnickoIme", user);
                cmd.Parameters.AddWithValue("@Lozinka", pass);
                cmd.Parameters.AddWithValue("@NovaUloga", uloga);
                cmd.Parameters.AddWithValue("@SpecPodatak", spec);
                cmd.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public Korisnik VratiKorisnikaPoClanu(int clanId)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.KORISNIK_VRATI_PO_CLANU";
                cmd.Parameters.AddWithValue("@ClanId", clanId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        return new Korisnik
                        {
                            KorisnickoIme = r["KorisnickoIme"].ToString(),
                            Lozinka = r["Lozinka"].ToString(),
                            Uloga = (Uloga)Enum.Parse(typeof(Uloga), r["Uloga"].ToString()),
                            Clan = new Clan
                            {
                                Id = (int)r["IdClana"],
                                Ime = r["Ime"].ToString(),
                                Prezime = r["Prezime"].ToString(),
                                BrojTelefona = r["BrojTelefona"].ToString(),
                                DatumUclanjenja = (DateTime)r["DatumUclanjenja"]
                            }
                        };
                    }
                }
                return null;
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public object VratiSpecificnePodatke(int clanId, Uloga uloga)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.CLAN_VRATI_SPECIFIKACIJU";
                cmd.Parameters.AddWithValue("@ClanId", clanId);
                cmd.Parameters.AddWithValue("@Uloga", uloga.ToString());
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        if (uloga == Uloga.Igrac)
                            return Tuple.Create(r["Rang"].ToString(), r["OstvareniPoeni"].ToString());
                        else if (uloga == Uloga.Moderator)
                            return r["BrojSertifikata"].ToString();
                        else
                            return r["BrojUgovora"].ToString();
                    }
                }
                return null;
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public void ObrisiClana(int clanId)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.CLAN_OBRISI";
                cmd.Parameters.AddWithValue("@ClanId", clanId);
                cmd.ExecuteNonQuery();
            }
            catch (SqlException ex)
            {
                throw new Exception(ex.Message);
            }
            finally
            {
                connection.CloseConnection();
            }
        }

        public dynamic VratiStatistiku(int clanId)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.IGRAC_VRATI_STATISTIKU";
                cmd.Parameters.AddWithValue("@IdIgraca", clanId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        return new
                        {
                            BrojTurnira = r["BrojTurnira"].ToString(),
                            UkupnoPoena = r["UkupnoPoena"].ToString(),
                            BrojPobeda = r["BrojPobeda"].ToString(),
                            Procenat = r["ProcenatPobeda"].ToString()
                        };
                    }
                }
                return null;
            }
            catch (SqlException ex) { throw new Exception(ex.Message); }
            finally { connection.CloseConnection(); }
        }

        public (int brTurnira, decimal poeni, int pobede, decimal procenat)
            VratiStatistikuIgraca(int idIgraca)
        {
            try
            {
                connection.OpenConnection();
                SqlCommand cmd = connection.CreateCommand();
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandText = "api_win.IGRAC_VRATI_STATISTIKU";
                cmd.Parameters.AddWithValue("@IdIgraca", idIgraca);
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        return (
                            reader["BrojTurnira"] != DBNull.Value ? (int)reader["BrojTurnira"] : 0,
                            reader["UkupnoPoena"] != DBNull.Value ? (decimal)reader["UkupnoPoena"] : 0,
                            reader["BrojPobeda"] != DBNull.Value ? (int)reader["BrojPobeda"] : 0,
                            reader["ProcenatPobeda"] != DBNull.Value ? (decimal)reader["ProcenatPobeda"] : 0
                        );
                    }
                }
                return (0, 0, 0, 0);
            }
            catch (SqlException ex) { throw new Exception(ex.Message); }
            finally { connection.CloseConnection(); }
        }
    }
}
