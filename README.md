# 🚛 Predicción de Desgaste de Neumáticos - Machine Learning

## 📋 Descripción del Proyecto

Este proyecto utiliza **Machine Learning** para predecir el desgaste acumulado de neumáticos en flotas de vehículos comerciales, permitiendo implementar estrategias de **mantenimiento predictivo** que optimizan costos operativos y mejoran la seguridad.

## 🎯 Objetivo

Desarrollar un modelo predictivo que estime con alta precisión el desgaste de neumáticos basándose en:
- Características técnicas (marca, modelo, tamaño)
- Patrones operativos (esquema de uso, kilometraje)
- Factores geográficos (país, ciudad)
- Métricas calculadas (desgaste por kilómetro)

## 📊 Resultados del Modelo

### Modelo XGBoost - Métricas de Rendimiento

| Métrica | Entrenamiento | Prueba |
|---------|---------------|--------|
| **R²** | 99.46% | **99.38%** |
| **RMSE** | 0.2963 mm | **0.3169 mm** |
| **MAE** | 0.1532 mm | **0.1603 mm** |

### 🏆 Características Principales

**Top 3 Variables Predictoras:**
1. 🥇 `wear_per_km` (42.7%) - Tasa de desgaste por kilómetro
2. 🥈 `accumulated_travel` (41.6%) - Kilometraje acumulado
3. 🥉 `life` (4.5%) - Ciclo de vida del neumático

## 🛠️ Tecnologías Utilizadas

- **Python 3.x**
- **Pandas** - Manipulación de datos
- **NumPy** - Operaciones numéricas
- **Scikit-learn** - Preprocesamiento y evaluación
- **XGBoost** - Modelo de Machine Learning
- **Matplotlib / Seaborn** - Visualización de datos
- **Jupyter Notebook** - Desarrollo interactivo

## 📁 Estructura del Proyecto

```
proyecto_final/
│
├── proyecto_final.ipynb    # Notebook principal con análisis y modelo
├── dataset.sql             # Script SQL para extracción de datos
├── README.md               # Documentación del proyecto
├── .gitignore             # Archivos ignorados por Git
└── requirements.txt        # Dependencias de Python
```

## 🚀 Instalación y Uso

### 1. Clonar el repositorio
```bash
git clone https://github.com/TU_USUARIO/proyecto_final.git
cd proyecto_final
```

### 2. Crear entorno virtual (recomendado)
```bash
python -m venv venv
# Windows
venv\Scripts\activate
# Linux/Mac
source venv/bin/activate
```

### 3. Instalar dependencias
```bash
pip install -r requirements.txt
```

### 4. Ejecutar el notebook
```bash
jupyter notebook proyecto_final.ipynb
```

## 📈 Proceso de Desarrollo

1. **Extracción de Datos** - Consulta SQL a base de datos operativa
2. **Análisis Exploratorio (EDA)** - Identificación de patrones y outliers
3. **Feature Engineering** - Creación de `wear_per_km` (variable clave)
4. **Preprocesamiento** - Encoding de variables categóricas
5. **Entrenamiento** - Modelo XGBoost con optimización
6. **Evaluación** - Validación con métricas de regresión
7. **Interpretación** - Análisis de importancia de características

## 💡 Insights Clave

- ✅ **Precisión excepcional**: Error promedio de solo 0.16mm
- ✅ **Feature Engineering efectivo**: `wear_per_km` mejora el modelo en +82.6% (R²)
- ✅ **Sin overfitting**: Diferencia mínima entre train/test (0.08%)
- ✅ **Modelo production-ready**: Listo para despliegue operativo

## 🎯 Aplicaciones Empresariales

- 📊 **Mantenimiento Predictivo**: Planificación anticipada de reemplazos
- 💰 **Reducción de Costos**: Optimización de inventario y compras
- 🔍 **Detección de Anomalías**: Identificación temprana de problemas mecánicos
- 🚨 **Gestión de Riesgos**: Prevención de fallas catastróficas

## 📝 Próximos Pasos

- [ ] Implementar sistema de alertas automáticas
- [ ] Crear API REST para predicciones en tiempo real
- [ ] Desarrollar dashboard interactivo con Streamlit/Dash
- [ ] Integrar con sistemas de gestión de flotas
- [ ] Validación con datos de producción

## 👤 Autor

**Tu Nombre**
- GitHub: [@tu_usuario](https://github.com/tu_usuario)
- LinkedIn: [Tu Perfil](https://linkedin.com/in/tu-perfil)

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.

## 🙏 Agradecimientos

Proyecto desarrollado como parte del Bootcamp de Data Science.

---

⭐ Si este proyecto te resulta útil, ¡no olvides darle una estrella en GitHub!
