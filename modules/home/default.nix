{
  # Portable: must evaluate on both Linux and macOS
  dev = import ./dev;
  # Linux only: never import on macOS hosts
  desktop = import ./desktop;
}
