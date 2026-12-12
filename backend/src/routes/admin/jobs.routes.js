/**
 * Admin Job Management Routes
 *
 * Routes:
 *  GET    /   — List all jobs (status/service filter, search, pagination)
 */

import { Router } from 'express';
import * as jobsController from '../../controllers/admin/jobs.controller.js';
import { protect } from '../../middleware/auth.js';
import { authorize } from '../../middleware/role.js';

const router = Router();

router.get('/', protect, authorize('admin'), jobsController.getAllJobs);

export default router;
