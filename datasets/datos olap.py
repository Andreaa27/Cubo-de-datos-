import pandas as pd

# Cargar los dataset
df1 = pd.read_csv(r"C:\enfermedades_contagiosas_mexico.csv", sep=',')
df2 = pd.read_csv(r"C:\covid_registros.csv", sep=',')
df3 = pd.read_csv(r"C:\Hipertension_Arterial.csv", sep=',')

# Limpiar espacios en los nombres de columnas
df1.columns = df1.columns.str.strip()
df2.columns = df2.columns.str.strip()
df3.columns = df3.columns.str.strip()

# Imprimir encabezados 
print("Columnas de df1:", df1.columns.tolist())
print("Columnas de df2:", df2.columns.tolist())
print("Columnas de df3:", df3.columns.tolist())

# Seleccionar columnas relevantes
df1 = df1[['Sexo', 'Edad', 'Hipertension', 'tipo_enfermedad']]
df2 = df2[['Sexo', 'Edad', 'Hipertension']]
df3 = df3[['Sexo', 'Edad', 'Hipertension', 'masa_corporal', 'actividad_total']]

# Normalizar 'tipo_enfermedad' en df1
df1['tipo_enfermedad'] = df1['tipo_enfermedad'].map({'dengue': 1, 'respiratoria': 2}).fillna(3)

# Normalizar 'Hipertension' 0 no tiene , 1 si 
def normalize_hipertension(x):
    try:
        x = int(x)
        return 1 if x == 1 else 0
    except:
        return 0

df1['Hipertension'] = df1['Hipertension'].apply(normalize_hipertension)
df2['Hipertension'] = df2['Hipertension'].apply(normalize_hipertension)
df3['Hipertension'] = df3['Hipertension'].apply(normalize_hipertension)

# Normalizar 'Sexo': Mujer=1, Hombre=0
sexo_map = {'Mujer': 1, 'Hombre': 0}
df1['Sexo'] = df1['Sexo'].map(sexo_map)
df2['Sexo'] = df2['Sexo'].map(sexo_map)
df3['Sexo'] = df3['Sexo'].map(sexo_map)

# Añadir columnas faltantes
df2['tipo_enfermedad'] = None
df2['masa_corporal'] = None
df2['actividad_total'] = None

df1['masa_corporal'] = None
df1['actividad_total'] = None

df3['tipo_enfermedad'] = None

# Concatenar todos los datasets
df_final = pd.concat([df1, df2, df3], ignore_index=True)

# Reemplazar valores nulos por 0 si se desea
df_final.fillna(0, inplace=True)

# Mostrar las primeras filas
print(df_final.head())

# Guardar el dataset final 
df_final.to_csv(r"C:\dataset_combinado.csv", index=False)
