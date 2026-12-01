-- ONDA VIVA · Datos ficticios iniciales
-- Ejecutar una sola vez en un proyecto vacío. No crea usuarios Auth.
insert into public.presenters (code, full_name) values
('OV001','Andrés Pinto'),('OV002','Valentina Mora'),('OV003','Mateo Ríos'),
('OV004','Isabella Torres'),('OV005','Samuel Herrera'),('OV006','Camila Vega'),
('OV007','Santiago León'),('OV008','Mariana Cruz'),('OV009','Daniela Paredes'),
('OV010','Nicolás Castro'),('OV011','Lucía Cárdenas'),('OV012','Gabriel Flores'),
('OV013','Emilia Salazar'),('OV014','Tomás Molina'),('OV015','Sofía Reyes'),
('OV016','Joaquín Silva'),('OV017','Antonella Ruiz'),('OV018','Sebastián Ortiz'),
('OV019','Renata López'),('OV020','Martín Acosta'),('OV021','Julieta Navarro'),
('OV022','Benjamín Vargas'),('OV023','Manuela Cabrera'),('OV024','Thiago Romero'),
('OV025','Paula Méndez'),('OV026','Emiliano Díaz'),('OV027','Abril Jiménez'),
('OV028','Lucas Guerrero'),('OV029','Victoria Peña'),('OV030','Felipe Rojas'),
('OV031','Carolina Núñez'),('OV032','Agustín Cabrera'),('OV033','Sara Benítez'),
('OV034','Bruno Medina');

insert into public.programs (name, description) values
('Despierta Onda','Apertura y actualidad juvenil'),
('Frecuencia Campus','Vida estudiantil y comunidad'),
('Conexión en Vivo','Música, entrevistas y participación'),
('Zona Indie','Nuevas propuestas musicales'),
('Última Frecuencia','Cierre de programación');

-- Franjas de ejemplo: lunes a sábado (1=lunes ... 6=sábado).
with p as (select id, name from public.programs)
insert into public.program_slots (program_id, day_of_week, start_time, end_time)
select id, d, s::time, e::time
from p
cross join (values
  (1,'07:00','09:00'),(2,'09:00','11:00'),(3,'11:00','13:00'),
  (4,'15:00','17:00'),(5,'17:00','19:00')
) as slots(d,s,e);

-- Horarios laborales y registros de prueba se cargarán en una siguiente entrega
-- para que puedan generarse con coherencia respecto de las asignaciones y fechas.
