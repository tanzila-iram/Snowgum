-- Updates spree_assets to have unique position value where we identify assets/images of same variant having non-unique position.
-- New ordering is based on admin sort order, which is asset position, then variant position.
UPDATE spree_assets SET position = temp.row_position
FROM (
  SELECT spree_assets.id, spree_variants.sku,
      ROW_NUMBER() OVER (PARTITION BY spree_variants.sku ORDER BY spree_assets.position, spree_variants.position) AS row_position

  FROM spree_assets
         JOIN spree_variants ON (spree_variants.id = spree_assets.viewable_id)
         JOIN spree_products ON (spree_products.id = spree_variants.product_id)

  WHERE EXISTS (
    SELECT *
    FROM spree_assets inner_sa
    WHERE inner_sa.id <> spree_assets.id
      AND inner_sa.viewable_id = spree_assets.viewable_id
      AND inner_sa.position = spree_assets.position)
) AS temp
WHERE spree_assets.id = temp.id;
