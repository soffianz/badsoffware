class_name Processes
extends RefCounted
## The ten processes, one per orbit. COSTS = base level cost (ping is free to start).

const NAMES: Array[String] = ["ping", "cron", "cache", "daemon", "swap", "thread", "socket", "buffer", "packet", "root"]
const COSTS: Array[float] = [2.0, 50.0, 1200.0, 3e4, 8e5, 2.2e7, 6.5e8, 2e10, 6.5e11, 2.2e13]
