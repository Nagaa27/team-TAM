const crypto = require('crypto');

const ALLOWED_MIME_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);
const MAX_IMAGE_BYTES = 10 * 1024 * 1024; // 10 MB

/**
 * Create a 400 validation error for invalid image inputs.
 */
function createImageError(code, message) {
    const error = new Error(message);
    error.statusCode = 400;
    error.code = code;
    return error;
}

/**
 * Parse width and height from PNG, JPEG, or WebP buffer headers.
 * Returns null dimensions if the header cannot be parsed.
 */
function parseDimensions(buffer, mimeType) {
    if (!Buffer.isBuffer(buffer) || buffer.length < 24) {
        return { width: null, height: null };
    }

    if (mimeType === 'image/png' && buffer.toString('ascii', 1, 4) === 'PNG') {
        return {
            width: buffer.readUInt32BE(16),
            height: buffer.readUInt32BE(20)
        };
    }

    if (mimeType === 'image/jpeg' && buffer[0] === 0xff && buffer[1] === 0xd8) {
        let offset = 2;
        while (offset + 9 < buffer.length) {
            if (buffer[offset] !== 0xff) break;
            const marker = buffer[offset + 1];
            // SOF0 (0xC0) or SOF2 (0xC2)
            if (marker === 0xc0 || marker === 0xc2) {
                return {
                    height: buffer.readUInt16BE(offset + 5),
                    width: buffer.readUInt16BE(offset + 7)
                };
            }
            const segmentLength = buffer.readUInt16BE(offset + 2);
            if (segmentLength < 2) break;
            offset += 2 + segmentLength;
        }
        return { width: null, height: null };
    }

    if (mimeType === 'image/webp' && buffer.toString('ascii', 0, 4) === 'RIFF') {
        const chunkType = buffer.toString('ascii', 12, 16);
        if (chunkType === 'VP8 ' && buffer.length >= 30) {
            return {
                width: buffer.readUInt16LE(26) & 0x3fff,
                height: buffer.readUInt16LE(28) & 0x3fff
            };
        }
        if (chunkType === 'VP8L' && buffer.length >= 25) {
            const bits = buffer.readUInt32LE(21);
            return {
                width: (bits & 0x3fff) + 1,
                height: ((bits >> 14) & 0x3fff) + 1
            };
        }
    }

    return { width: null, height: null };
}

/**
 * Decode a base64 image string (data URI or raw base64) into a normalized file object.
 */
function decodeBase64Image(base64Input, fieldName) {
    if (typeof base64Input !== 'string' || !base64Input.trim()) {
        return null;
    }

    let mimeType = 'image/jpeg';
    let rawBase64 = base64Input.trim();

    const dataUriMatch = rawBase64.match(/^data:(image\/[a-zA-Z0-9.+-]+);base64,(.+)$/);
    if (dataUriMatch) {
        mimeType = dataUriMatch[1].toLowerCase();
        rawBase64 = dataUriMatch[2];
    }

    const buffer = Buffer.from(rawBase64, 'base64');
    if (buffer.length === 0) {
        throw createImageError('INVALID_IMAGE_BASE64', `${fieldName} contains invalid or empty base64 data`);
    }

    return {
        originalname: `${fieldName}.${mimeType.split('/')[1] || 'jpg'}`,
        mimetype: mimeType,
        size: buffer.length,
        buffer
    };
}

/**
 * Validate and extract clean dummy metadata from an uploaded image.
 */
function inspectSingleImage(file, fieldName) {
    if (!file) return null;

    if (!ALLOWED_MIME_TYPES.has(file.mimetype)) {
        throw createImageError(
            'UNSUPPORTED_IMAGE_TYPE',
            `${fieldName} must be JPEG, PNG, or WebP (received: ${file.mimetype})`
        );
    }

    if (file.size > MAX_IMAGE_BYTES || file.buffer.length > MAX_IMAGE_BYTES) {
        throw createImageError(
            'IMAGE_TOO_LARGE',
            `${fieldName} exceeds maximum allowed size of 10MB`
        );
    }

    const { width, height } = parseDimensions(file.buffer, file.mimetype);
    const sha256Short = crypto.createHash('sha256').update(file.buffer).digest('hex').slice(0, 12);

    return {
        filename: file.originalname,
        mime_type: file.mimetype,
        size_bytes: file.buffer.length,
        width,
        height,
        sha256_short: sha256Short,
        status: 'CLEANED_DUMMY_READY'
    };
}

/**
 * Process RGB and optional NIR images from multipart files or JSON base64 fields.
 * Produces clean metadata without forwarding raw binary data to UNO Q.
 */
function processImages({ files = {}, body = {} }) {
    const startedAt = Date.now();

    const rgbFile = files.rgb_image?.[0] || decodeBase64Image(body.image_base64_rgb, 'rgb_image');
    const nirFile = files.nir_image?.[0] || decodeBase64Image(body.image_base64_nir, 'nir_image');

    const rgb = inspectSingleImage(rgbFile, 'rgb_image');
    const nir = inspectSingleImage(nirFile, 'nir_image');

    return {
        has_image: Boolean(rgb || nir),
        rgb,
        nir,
        processing_ms: Date.now() - startedAt
    };
}

module.exports = {
    processImages,
    ALLOWED_MIME_TYPES,
    MAX_IMAGE_BYTES
};
