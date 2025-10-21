const express = require('express');
require('dotenv').config();
const router = express.Router();
const jwt = require('jsonwebtoken');
const pool = require("../db");
const userModel = require('../models/userModel');
const { verifyToken, isHospital, authConfig } = require('../authMiddleware');
const bcrypt = require('bcrypt');


// Hospital LOGIN Route
router.post('/hospital/login', async (req, res) => {
    const { email, password } = req.body;

    try {
        const [rows] = await pool.query("SELECT * FROM HospitalAccounts WHERE email = ?", [email]);

        if (rows.length === 0) return res.status(404).json({ error: "Hospital account not found." });

        const hospitalAccount = rows[0];
        const valid = await bcrypt.compare(password, hospitalAccount.password_hash);

        if (!valid) return res.status(401).json({ error: "Invalid credentials." });

        const token = jwt.sign(
            { id: hospitalAccount.id, role: 'hospital', hospital_id: hospitalAccount.hospital_id },
            process.env.JWT_SECRET,
            { expiresIn: '2h' }
        );

        res.json({ token, hospitalId: hospitalAccount.hospital_id });
    } catch (err) {
        console.error("Hospital login error:", err);
        res.status(500).json({ error: "Login failed." });
    }
});

  
  
  // GET Hospital Profile
router.get('/hospital/profile', verifyToken, isHospital, async (req, res) => {
    try {
        const [results] = await pool.query(
            "SELECT H.name, H.location, H.address, A.email FROM Hospitals H JOIN HospitalAccounts A ON H.hospital_id = A.hospital_id WHERE A.id = ?",
            [req.user.id]
        );

        if (results.length === 0) return res.status(404).json({ error: "Hospital not found." });

        res.json(results[0]);
    } catch (err) {
        console.error("Failed to fetch hospital profile:", err);
        res.status(500).json({ error: "Could not load profile." });
    }
});


// GET Hospital Requests
router.get('/hospital/requests', verifyToken, isHospital, async (req, res) => {
    try {
        const hospitalId = req.user.hospital_id;
        const [requests] = await pool.query(
            "SELECT * FROM donationrequests WHERE hospital_id = ? ORDER BY request_date DESC",
            [hospitalId]
        );

        res.json({ success: true, requests });
    } catch (error) {
        console.error("Error fetching hospital requests:", error);
        res.status(500).json({ error: "Failed to fetch requests." });
    }
});

// POST Requests
router.post('/hospital/send-request', verifyToken, isHospital, async (req, res) => {
  const { bloodType, quantity, isUrgent } = req.body;
  const hospitalId = req.user.hospital_id;

  if (!bloodType || !quantity) {
    return res.status(400).json({ error: "Missing required fields." });
  }

  try {
    // Insert donation request
    await pool.query(
      `INSERT INTO donationrequests 
       (user_id, blood_type, quantity, is_urgent, request_date, status, hospital_id)
       VALUES (?, ?, ?, ?, NOW(), 'pending', ?)`,
      [0, bloodType, quantity, isUrgent ? 1 : 0, hospitalId]
    );

    // Fetch hospital details 
    const [hospitalDetails] = await pool.query(
      "SELECT name, location, address FROM Hospitals WHERE hospital_id = ?",
      [hospitalId]
    );

    console.log("📝 New request received from:", hospitalDetails[0]?.name || "Unknown Hospital");

    res.status(201).json({ message: "Request submitted successfully." });

  } catch (error) {
    console.error("Error sending hospital request:", error);
    res.status(500).json({ error: "Failed to process hospital request." });
  }
});


  // Update Patient's status Route
  router.put('/hospital/patient/:id/status', verifyToken, isHospital, async (req, res) => {
    const patientId = req.params.id;
    const { status } = req.body;
    const isEligible = status === 'eligible' ? 1 : 0;
  
    try {
      // Check if patient exists
      const [users] = await pool.query("SELECT * FROM users WHERE id = ?", [patientId]);
  
      if (users.length === 0) {
        return res.status(404).json({ error: "Patient not found." });
      }
  
      // Insert a new eligibility record instead of updating
      await pool.query(
        `INSERT INTO donoreligibility 
         (user_id, check_date, is_eligible, reason, criteria_met, created_at, updated_at)
         VALUES (?, NOW(), ?, ?, ?, NOW(), NOW())`,
        [
          patientId,
          isEligible,
          'Status updated by hospital',
          JSON.stringify({ manualUpdate: true }) // for tracking
        ]
      );
  
      res.json({ message: "✅ Patient status updated successfully!" });
    } catch (err) {
      console.error("Error updating patient status:", err);
      res.status(500).json({ error: "Failed to update status." });
    }
  });

  // Get Donor's Eligbility
  router.get('/hospital/patient/:id/eligibility', verifyToken, isHospital, async (req, res) => {
    const patientId = req.params.id;

    try {
      const [rows] = await pool.query(
        `SELECT * FROM donoreligibility 
         WHERE user_id = ? 
         ORDER BY check_date DESC 
         LIMIT 1`,
        [patientId]
      );
  
      if (rows.length === 0) {
        return res.status(404).json({ error: "No eligibility data found for this patient." });
      }
  
      res.json(rows[0]);
    } catch (err) {
      console.error("Error fetching eligibility:", err);
      res.status(500).json({ error: "Failed to retrieve eligibility status." });
    }
  });  
  

module.exports = router;