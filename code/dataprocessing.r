## Data Processing

library(dplyr)
library(haven)

bmx = read_xpt("data/BMX_L.xpt")
demo = read_xpt("data/DEMO_L.xpt")
hdl = read_xpt("data/HDL_L.xpt")

# view variable names for each dataset
# names(bmx)
# names(demo)
# names(hdl)

# View variable labels
# sapply(bmx, attr, "label")
# sapply(demo, attr, "label")
# sapply(hdl, attr, "label")

df_merged = demo %>%
  left_join(bmx,  by = "SEQN") %>%
  left_join(hdl,  by = "SEQN")

# merge the 3 datasets
df_clean = df_merged %>%
  select(
    SEQN,
    RIAGENDR, RIDAGEYR, RIDRETH1, DMDEDUC2, INDFMPIR,
    BMXBMI, BMXWAIST, BMXHT, BMXWT,
    LBDHDD,
    WTMEC2YR, SDMVSTRA, SDMVPSU
  ) %>%
  rename(
    respondent_id             = SEQN,
    gender                    = RIAGENDR,
    age_years                 = RIDAGEYR,
    race_ethnicity            = RIDRETH1,
    education_level           = DMDEDUC2,
    income_to_poverty_ratio   = INDFMPIR,
    body_mass_index           = BMXBMI,
    waist_circumference_cm    = BMXWAIST,
    height_cm                 = BMXHT,
    weight_kg                 = BMXWT,
    hdl_cholesterol_mg_dl     = LBDHDD,
    exam_weight_2yr           = WTMEC2YR,
    strata                    = SDMVSTRA,
    psu                       = SDMVPSU
  )


# weighted data
library(survey)
# weighted survey design
df_design = svydesign(
  id = ~psu,
  strata = ~strata,
  weights = ~exam_weight_2yr,
  nest = TRUE,
  data = df_clean
)


saveRDS(df_clean, "data/df_clean.rds")
write.csv(df_clean, "data/df_clean.csv", row.names = FALSE)
