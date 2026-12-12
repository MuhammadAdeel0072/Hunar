/**
 * Admin Job (Service Request) Management Controller
 *
 * Responsibilities:
 *  - getAllJobs: Paginated list of all jobs, filterable by status and service,
 *    searchable by service/description/city. Includes status counts.
 *
 * Expiring an open job reuses the existing PATCH /api/jobs/:id/expire endpoint.
 */

import Job from '../../models/Job.js';
import { paginatedResponse } from '../../utils/response.js';

const escapeRegex = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

export const getAllJobs = async (req, res, next) => {
  try {
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
    const skip = (page - 1) * limit;

    const query = {};
    if (req.query.status) query.status = req.query.status;
    if (req.query.service) query.service = req.query.service;
    if (req.query.search) {
      const rx = { $regex: escapeRegex(String(req.query.search)), $options: 'i' };
      query.$or = [{ service: rx }, { description: rx }, { 'address.city': rx }];
    }

    const [jobs, total] = await Promise.all([
      Job.find(query)
        .populate('customerId', 'name email')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      Job.countDocuments(query),
    ]);

    return paginatedResponse(res, jobs, page, limit, total);
  } catch (error) {
    next(error);
  }
};
