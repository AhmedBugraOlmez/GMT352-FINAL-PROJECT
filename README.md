# Ankara Urban Heat Potential and Green Space Accessibility Analysis

## Project Overview

This project aims to develop a GIS-based decision support system to examine the relationship between urban land cover, potential heat-prone areas, and green space accessibility in Ankara, Türkiye.

Using CORINE Land Cover data, different land cover classes will be evaluated according to their potential contribution to urban heat. Based on this classification, a relative urban heat potential map will be produced. Green spaces will also be considered to evaluate their spatial accessibility.

The project will use QGIS for spatial analysis and PostgreSQL/PostGIS for spatial data management and querying.

## Objectives

- Analyze the spatial distribution of land cover types in urban Ankara.
- Classify land cover types according to their relative heat potential.
- Produce a relative urban heat potential map using CORINE data.
- Identify and examine urban green spaces.
- Evaluate accessibility to green spaces.
- Store and analyze spatial data using PostgreSQL/PostGIS.
- Develop spatial queries to support urban planning and decision-making.

## Study Area

The study area is the urban area of Ankara, Türkiye. The analysis will focus on the spatial distribution of land cover types and green spaces within the selected urban boundaries.

## Data Sources

- **CORINE Land Cover:** Land cover and land use classification data.
- **OpenStreetMap:** Green spaces and other relevant urban features.
- **Additional spatial datasets:** Administrative boundaries and other supporting data, depending on data availability.

## Methodology

1. Collect and prepare the required spatial datasets.
2. Import CORINE data into QGIS.
3. Group land cover classes according to their relative heat potential.
4. Assign scores to the selected land cover classes.
5. Generate a relative urban heat potential map.
6. Identify green spaces and perform accessibility analysis.
7. Store the prepared datasets in PostgreSQL/PostGIS.
8. Perform spatial queries and evaluate the results.

## Important Note

The heat potential map generated in this project will be based on land cover characteristics and assigned relative scores. It will not represent directly measured land surface or air temperature. Therefore, the results should be interpreted as a relative spatial assessment rather than an actual temperature map.

## Technologies

- QGIS
- PostgreSQL
- PostGIS
- CORINE Land Cover
- OpenStreetMap

## Sustainable Development Goals (SDGs)

This project primarily supports:

- **SDG 11 – Sustainable Cities and Communities**
- **SDG 3 – Good Health and Well-being**
- **SDG 13 – Climate Action**

The project aims to provide spatial information that may support urban planning and climate adaptation decisions.

<img width="2328" height="1884" alt="image" src="https://github.com/user-attachments/assets/584f9e3d-9e09-4c68-a2d0-d8fb5ce0cb98" />



```mermaid
flowchart TD
    Analyst[GIS Analyst]
    Planner[Urban Planner]

    subgraph System [Ankara Urban Heat and Green Space Accessibility System]
        UC1((View CORINE Data))
        UC2((Analyze Heat Potential))
        UC3((View Green Spaces))
        UC4((Perform 300m Proximity Analysis))
        UC5((Execute Spatial Queries))
        UC6((View Analysis Results))
    end

    Analyst --> UC1
    Analyst --> UC2
    Analyst --> UC3
    Analyst --> UC4
    Analyst --> UC5
    Analyst --> UC6

    Planner --> UC2
    Planner --> UC4
    Planner --> UC6
```

