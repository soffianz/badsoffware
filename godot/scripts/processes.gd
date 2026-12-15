class_name Processes
extends RefCounted
## The ten processes, one per orbit. COSTS = base level cost (ping is free to start).

const NAMES: Array[String] = ["ping", "cron", "cache", "daemon", "swap", "thread", "socket", "buffer", "packet", "root"]
const COSTS: Array[float] = [2.0, 50.0, 1200.0, 3e4, 8e5, 2.0e7, 5.2e8, 1.3e10, 3.6e11, 1.1e13]
