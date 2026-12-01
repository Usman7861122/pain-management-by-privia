// Interventional Pain Management lives at one address. Link to it directly (no redirect hop).
export const serviceHref = (id: string) =>
  id === 'interventional-pain-management' ? '/interventional-pain-management' : `/services/${id}`;
