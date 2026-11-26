UPDATE animals
SET photo_asset = CASE id
    WHEN 'vic' THEN 'assets/animals/vic.jpg'
    WHEN 'moka' THEN 'assets/animals/tao.jpg'
    WHEN 'luna-rio' THEN 'assets/animals/tao.jpg'
    WHEN 'pixel' THEN 'assets/animals/pixel.jpg'
    WHEN 'nala' THEN ''
    WHEN 'tao' THEN 'assets/animals/tao.jpg'
    WHEN 'nougat' THEN 'assets/animals/nougat.jpg'
    WHEN 'victoire' THEN 'assets/animals/vic.jpg'
    WHEN 'biscotte' THEN 'assets/animals/tao.jpg'
    WHEN 'plume' THEN ''
    WHEN 'simba' THEN ''
    WHEN 'mimi' THEN 'assets/animals/nougat.jpg'
    WHEN 'coco' THEN ''
    WHEN 'caramel' THEN ''
    WHEN 'pistache' THEN ''
    WHEN 'noisette' THEN ''
    WHEN 'shadow' THEN ''
    WHEN 'daisy' THEN 'assets/animals/vic.jpg'
    WHEN 'tiger' THEN 'assets/animals/nougat.jpg'
END
WHERE id IN (
    'vic', 'moka', 'luna-rio', 'pixel', 'nala', 'tao', 'nougat',
    'victoire', 'biscotte', 'plume', 'simba', 'mimi', 'coco', 'caramel',
    'pistache', 'noisette', 'shadow', 'daisy', 'tiger'
);

ALTER TABLE animals ALTER COLUMN photo_asset SET DEFAULT '';
