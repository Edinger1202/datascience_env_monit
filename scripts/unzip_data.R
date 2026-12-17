# define packages and in case their not instlled, install them and load them with library
pakete <- c("readr", "dplyr", "here")

for (p in pakete) {
  if (!requireNamespace(p, quietly = TRUE)) {
    install.packages(p)        # nur installieren, wenn es fehlt
  }
  library(p, character.only = TRUE)  # danach laden
}



# define which columns to keep from the data sets

keep <- c("TIMESTAMP_START", "TIMESTAMP_END", "TA_F", "SW_IN_F", "VPD_F", "P_F",
          "NETRAD", "G_F_MDS", "H_F_MDS", "H_F_MDS_QC", "LE_F_MDS", "LE_F_MDS_QC",
          "NEE_VUT_REF", "NEE_VUT_REF_QC", "GPP_NT_VUT_REF", "RECO_NT_VUT_REF")


# define function to read half-hourly data from zips
read_fluxnet_hh <- function(zip_file, keep, exdir = here("data", "raw", "unzipped")) {
  
  # get site ID from file name e.g. "AU-Whr" from "FLX_AU-Whr_FLUXNET_....zip"
  site_id <- regmatches(basename(zip_file),
                        regexpr("[A-Z]{2}-[A-Za-z0-9]{3}", basename(zip_file)))
  
  # find half-hourly file in ZIP and unzip it
  hh_name <- grep("FLUXMET_HH", unzip(zip_file, list = TRUE)$Name, value = TRUE)
  unzip(zip_file, files = hh_name, exdir = exdir)
  
  # read data, define NAs and reshape timestamp 
  read_csv(file.path(exdir, hh_name),
           na = "-9999",
           col_select = any_of(keep),
           col_types = cols(TIMESTAMP_START = "c", TIMESTAMP_END = "c", .default = "d")) |>
    mutate(time = as.POSIXct(TIMESTAMP_START, format = "%Y%m%d%H%M", tz = "UTC"),
           site = site_id,
           .before = 1)          # time und site als erste Spalten
}

# find all zip files
zip_files <- list.files(here("data", "raw"), pattern = "\\.zip$", full.names = TRUE)

# start function
hh <- lapply(zip_files, read_fluxnet_hh, keep = keep) |>
  bind_rows()

# Kontrolle
count(hh, site)
