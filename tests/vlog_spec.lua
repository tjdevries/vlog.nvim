local eq = assert.are.same

describe("vlog", function()
  local plugin_name
  local logfile

  before_each(function()
    plugin_name = string.format("vlog_test_%d_%d", vim.fn.getpid(), math.random(100000, 999999))
    logfile = string.format("%s/%s.log", vim.fn.stdpath("data"), plugin_name)
    vim.fn.mkdir(vim.fn.stdpath("data"), "p")
    os.remove(logfile)
  end)

  after_each(function()
    os.remove(logfile)
  end)

  local function read_log()
    local f = assert(io.open(logfile, "r"), "expected log file to exist: " .. logfile)
    local content = f:read("*a")
    f:close()
    return content
  end

  it("returns the new logger object from log.new", function()
    local vlog = require("vlog")
    local logger = vlog.new({
      plugin = plugin_name,
      use_console = false,
      use_file = true,
      level = "trace",
    })

    assert.is_table(logger)
    assert.is_function(logger.info)
    assert.is_function(logger.fmt_info)

    logger.info("hello", 42)
    local content = read_log()
    assert.truthy(content:find("hello 42", 1, true))
  end)

  it("formats arguments in fmt_<level> methods", function()
    local vlog = require("vlog")
    local logger = vlog.new({
      plugin = plugin_name,
      use_console = false,
      use_file = true,
      level = "trace",
    })

    assert.is_table(logger)
    logger.fmt_info("hello %s count=%s", "world", 7)
    logger.fmt_warn("nil=%s val=%s", nil, "ok")

    local content = read_log()
    assert.truthy(content:find('hello "world" count=7', 1, true))
    assert.truthy(content:find('nil=nil val="ok"', 1, true))
  end)

  it("respects log level threshold in fmt_<level>", function()
    local vlog = require("vlog")
    local logger = vlog.new({
      plugin = plugin_name,
      use_console = false,
      use_file = true,
      level = "warn",
    })

    assert.is_table(logger)
    logger.fmt_info("should not log %s", "ignored")
    eq(nil, io.open(logfile, "r"))

    logger.fmt_error("should log %s", "shown")
    local content = read_log()
    assert.truthy(content:find('should log "shown"', 1, true))
  end)

  it("formats arguments in standalone fmt_<level> methods", function()
    local vlog = require("vlog")
    vlog.new({
      plugin = plugin_name,
      use_console = false,
      use_file = true,
      level = "trace",
    }, true)

    vlog.fmt_info("standalone %s", "ok")
    local content = read_log()
    assert.truthy(content:find('standalone "ok"', 1, true))
  end)
end)
