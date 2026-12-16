/**
 * Club feed photos: shrink on the phone, upload to the private "club-photos"
 * bucket, and get short-lived links to show them.
 */
import { supabase } from "@/integrations/supabase/client";

export const PHOTO_BUCKET = "club-photos";
const MAX_SIDE = 1600;
const QUALITY = 0.82;
/** Signed links last an hour; the feed refetches long before that matters. */
const LINK_SECONDS = 60 * 60;

/**
 * Redraws the photo at most 1600px on its long side as JPEG. Redrawing drops
 * the file's metadata, including where the photo was taken.
 */
export async function shrinkPhoto(file: File): Promise<Blob> {
  if (!file.type.startsWith("image/")) throw new Error("not an image");
  let source: ImageBitmap | HTMLImageElement;
  try {
    source = await createImageBitmap(file, { imageOrientation: "from-image" } as ImageBitmapOptions);
  } catch {
    // Older Safari: fall back to an <img>.
    source = await new Promise<HTMLImageElement>((resolve, reject) => {
      const img = new Image();
      const url = URL.createObjectURL(file);
      img.onload = () => { URL.revokeObjectURL(url); resolve(img); };
      img.onerror = () => { URL.revokeObjectURL(url); reject(new Error("could not read image")); };
      img.src = url;
    });
  }
  const w = "naturalWidth" in source ? source.naturalWidth : source.width;
  const h = "naturalHeight" in source ? source.naturalHeight : source.height;
  const scale = Math.min(1, MAX_SIDE / Math.max(w, h));
  const canvas = document.createElement("canvas");
  canvas.width = Math.round(w * scale);
  canvas.height = Math.round(h * scale);
  const ctx = canvas.getContext("2d");
  if (!ctx) throw new Error("no canvas");
  ctx.drawImage(source, 0, 0, canvas.width, canvas.height);
  if ("close" in source) source.close();
  return new Promise((resolve, reject) =>
    canvas.toBlob((b) => (b ? resolve(b) : reject(new Error("could not encode image"))), "image/jpeg", QUALITY),
  );
}

/** Uploads to "<user id>/<random>.jpg" and returns that path. */
export async function uploadPhoto(userId: string, photo: Blob): Promise<string> {
  const path = `${userId}/${crypto.randomUUID()}.jpg`;
  const { error } = await supabase.storage.from(PHOTO_BUCKET).upload(path, photo, { contentType: "image/jpeg", upsert: false });
  if (error) throw error;
  return path;
}

/** Best effort: a leftover file is harmless, so errors are ignored. */
export async function removePhotos(paths: (string | null | undefined)[]): Promise<void> {
  const list = paths.filter((p): p is string => !!p);
  if (list.length) await supabase.storage.from(PHOTO_BUCKET).remove(list);
}

/** Signed links for a batch of paths, keyed by path. */
export async function photoLinks(paths: string[]): Promise<Record<string, string>> {
  if (!paths.length) return {};
  const { data, error } = await supabase.storage.from(PHOTO_BUCKET).createSignedUrls(paths, LINK_SECONDS);
  if (error || !data) return {};
  const out: Record<string, string> = {};
  data.forEach((d) => { if (d.path && d.signedUrl) out[d.path] = d.signedUrl; });
  return out;
}
