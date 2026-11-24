# Архитектура

[English](Architecture)

Проверенный тракт: Go Generator → Elixir Relay → Go Parallel Node → Elixir Relay → Go Sink.

Elixir принимает постоянные TCP-соединения, связывает зарегистрированные узлы с процессами соединений и пересылает DATA по карте, полученной от Prolog. Решение и ограничения маршрутизации описаны в [ADR-002](ADR-002-Logical-Topology-Map-RU).

BEAM Acker принимает BEGIN (0x07) и COMPLETE (0x08). Сквозной прогон подтвердил завершение цепочки внутри Acker; отправка GLOBAL_ACK (0x09) обратно в Go пока не реализована.
