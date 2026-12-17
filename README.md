# Datastory: *OA monitoring 2024: OA share remains stable at around 80 percent*

*More than three quarters of new publications resulting from SNSF-funded research are open access (OA). Machine-readable Creative Commons licences set out the terms of use in detail.*

[English](https://data.snf.ch/stories/open-access-publications-monitoring-2024-en.html)\
[German](https://data.snf.ch/stories/open-access-publikationen-monitoring-2024-de.html)\
[French](https://data.snf.ch/stories/publications-en-libre-acces-monitoring-2024-fr.html)

**Author(s)**: Tobias Philipp, Simon Gorin

**Publication date**: 17.12.2026

# Data description

The data used in this data story are available in the folder data. The dataset is called `publications_2024_sept_2026.csv`.

## `publications_2024_sept_2026.csv`

The data are a combination of:

-   scientific publications reported by SNSF-funded researchers and published in 2023 that are accessible via the [datasets section](https://data.snf.ch/datasets) of the SNSF Data Portal.
-   scientific publications retrieved from the [Crossref](https://www.crossref.org/) database and indicated as supported by the SNSF.
-   scientific publications retrieved from the [Dimensions](https://app.dimensions.ai/discover/publication) database and indicated as supported by the SNSF.
-   scientific publications retrieved from the [OpenAlex](https://openalex.org/) database and indicated as supported by the SNSF.

To determine the Open Access status of the publications present in the dataset, we queried the [Unpaywall API](https://unpaywall.org/products/api) using the DOI of the publications. This final dataset contains information about 17480 publications related to the SNSF funding activities. Please note that 837 publications for which the Open Access status could not be determined, and 965 books/monographs, are not included in the analyses reported in the data stories. However, these publications remains available in the dataset. Each row corresponds to a single publication. Here is a description of the variables:

-   `doi`:  the Digital Object Identifier of the publication.
-   `id`: the ID of the publication (each publication can have several IDs that can be parsed using `;`).
-   `publication_date`: the publication date of the publication (YYYY-MM-DD).
-   `type`: the type of publication (a publication can have different types when different sources point to the same location; the types can be parsed using `,`).
-   `main_discipline_level1`: the research area related to the grants involved in the publication.
-   `snsf_grant_number`: the SNSF unique identifier of the grant associated to the publication (can be used in the [Grant Search](https://data.snf.ch/grants) of the SNSF Data Portal).
-   `source`: whether the information were retrieved via the SNSF Data Portal, Crossref, Dimension, OpenAlex, or a combination of them (`DP` = Data portal and the source can be parsed using `,`).
-   `up_journal_is_oa`: whether the publication journal is Open Access according to Unpaywall.
-   `up_journal_issn`: the publication journal ISSN number (retrieved via Unpaywall) (a journal can have several ISSN numbers that can be parsed using `,`).
-   `up_year`: the publication year of the publication (retrieved via Unpaywall).
-   `up_oa_status`: the Open Access status of the publication (retrieved via Unpaywall).
-   `up_version`: the version of the publication (retrieved via Unpaywall).
-   `up_host_type`: whether the Open Access version of the publication is hosted by the `publisher` or in a `repository` (retrieved via Unpaywall).
-   `up_license`: the license associated to the publication (retrieved via Unpaywall).
-   `oa_status`: 
the Open Access status of the publication, defined based on the different information. retrieved via Unpaywall and the SNSF regulations (`unknown`, `hybrid`, `green`, `gold`, `other OA`, or `closed`).
