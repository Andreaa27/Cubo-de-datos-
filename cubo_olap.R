# Instalar paquetes
# install.packages("dplyr")
# install.packages("plotly")
# install.packages("readr")

library(dplyr)
library(plotly)
library(readr)

#  1. Leer datos 
ruta <- "C:/dataset_combinado.csv"
datos <- read_csv(ruta)


# 2.Crear rangos de edad 
datos <- datos %>%
  mutate(EdadGrupo = cut(
    Edad, 
    breaks = seq(0, max(Edad, na.rm = TRUE)+10, by = 10),
    include.lowest = TRUE,
    right = FALSE
  ))


# 3. Resumir datos 
resumen <- datos %>%
  group_by(Sexo, EdadGrupo, tipo_enfermedad) %>%
  summarise(
    CasosHipertension = sum(Hipertension),   # Para contar positivos (1) 
    #CasosHipertension = sum(Hipertension == 0), # Para contar negativos (0)
    .groups = "drop" )


#  4. Mapear coordenadas  
x_map <- setNames(0:(length(unique(resumen$Sexo))-1), unique(resumen$Sexo))
y_map <- setNames(0:(length(unique(resumen$EdadGrupo))-1), unique(resumen$EdadGrupo))
z_map <- setNames(0:(length(unique(resumen$tipo_enfermedad))-1), unique(resumen$tipo_enfermedad))

resumen <- resumen %>%
  mutate(
    x = x_map[as.character(Sexo)],
    y = y_map[as.character(EdadGrupo)],
    z = z_map[as.character(tipo_enfermedad)]
  )

# 5. Graficar cubo OLAP 
fig <- plot_ly(
  resumen,
  x = ~x,
  y = ~y,
  z = ~z,
  type = "scatter3d",
  mode = "markers+text",
  text = ~paste("Casos:", CasosHipertension),
  marker = list(
    size = 6,
    color = ~CasosHipertension,
    colorscale = "Viridis",
    opacity = 0.8
  )
) %>%
  layout(
    scene = list(
      xaxis = list(
        title = "Sexo",
        tickvals = 0:(length(unique(resumen$Sexo))-1),
        ticktext = unique(resumen$Sexo)
      ),
      yaxis = list(
        title = "Edad (Grupos)",
        tickvals = 0:(length(unique(resumen$EdadGrupo))-1),
        ticktext = unique(resumen$EdadGrupo)
      ),
      zaxis = list(
        title = "Tipo Enfermedad",
        tickvals = 0:(length(unique(resumen$tipo_enfermedad))-1),
        ticktext = unique(resumen$tipo_enfermedad)
      )
    ),
    title = "Cubo OLAP (Casos de Hipertension)"
  )

# Mostrar gráfico
fig

