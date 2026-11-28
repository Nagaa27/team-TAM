const router = require('express').Router();
const multer = require('multer');
const {
    healthCheck,
    analyzeInspection,
    getHistory
} = require('../controllers/inspectionController');

const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fileSize: 10 * 1024 * 1024
    }
});

const uploadImages = upload.fields([
    { name: 'rgb_image', maxCount: 1 },
    { name: 'nir_image', maxCount: 1 }
]);

router.get('/api/health', healthCheck);
router.post('/api/inspections/analyze', uploadImages, analyzeInspection);
router.get('/api/inspections/history', getHistory);

module.exports = router;