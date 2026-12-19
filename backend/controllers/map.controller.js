const https = require('https');

exports.getDirections = (req, res) => {
    const { origin, destination } = req.query;

    if (!origin || !destination) {
        return res.status(400).json({ error: 'Origin and destination are required' });
    }

    const apiKey = process.env.GOOGLE_MAPS_API_KEY;
    if (!apiKey) {
        return res.status(500).json({ error: 'Server missing Google Maps API Key' });
    }

    const url = `https://maps.googleapis.com/maps/api/directions/json?origin=${origin}&destination=${destination}&key=${apiKey}`;

    https.get(url, (apiRes) => {
        let data = '';

        apiRes.on('data', (chunk) => {
            data += chunk;
        });

        apiRes.on('end', () => {
            try {
                const json = JSON.parse(data);
                res.status(apiRes.statusCode).json(json);
            } catch (error) {
                res.status(500).json({ error: 'Error parsing Google Maps response' });
            }
        });
    }).on('error', (err) => {
        res.status(500).json({ error: 'Failed to reach Google Maps API', details: err.message });
    });
};
