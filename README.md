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


## Use Case Diagram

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




### 2. Sequence Diagram

```markdown
## Sequence Diagram

```mermaid
sequenceDiagram
    actor Analyst as GIS Analyst
    participant QGIS
    participant PostGIS as PostgreSQL/PostGIS
    participant Data as Spatial Data

    Analyst->>QGIS: Request heat potential analysis
    QGIS->>PostGIS: Send spatial SQL query
    PostGIS->>Data: Retrieve CORINE land cover records
    Data-->>PostGIS: Return land cover data
    PostGIS->>PostGIS: Calculate weighted heat potential index
    PostGIS-->>QGIS: Return analysis results
    QGIS-->>Analyst: Display heat potential map

    Analyst->>QGIS: Request green space accessibility
    QGIS->>PostGIS: Query 300m buffer data
    PostGIS->>Data: Retrieve park and buffer records
    Data-->>PostGIS: Return spatial data
    PostGIS-->>QGIS: Return accessibility results
    QGIS-->>Analyst: Display accessibility map





    
### 3. Class Diagram

```markdown
## Class Diagram

```mermaid
classDiagram
    class Neighborhood {
        +int neighborhood_id
        +string name
        +string district
        +geometry boundary
    }

    class Land_Cover_Class {
        +int class_id
        +string corine_code
        +string class_name
        +int heat_potential_score
    }

    class Land_Cover {
        +int land_cover_id
        +int neighborhood_id
        +int class_id
        +double area_ha
        +geometry geom
    }

    class Green_Space {
        +int green_space_id
        +int neighborhood_id
        +string name
        +string green_space_type
        +geometry geom
    }

    class Heat_Assessment {
        +int assessment_id
        +int neighborhood_id
        +double heat_potential_index
        +string risk_category
        +date assessment_date
    }

    class Accessibility_Analysis {
        +int accessibility_id
        +int neighborhood_id
        +int green_space_id
        +double proximity_distance_m
        +string accessibility_category
    }

    Neighborhood "1" --> "*" Land_Cover
    Land_Cover_Class "1" --> "*" Land_Cover
    Neighborhood "1" --> "*" Green_Space
    Neighborhood "1" --> "*" Heat_Assessment
    Neighborhood "1" --> "*" Accessibility_Analysis
    Green_Space "0..1" --> "*" Accessibility_Analysis
