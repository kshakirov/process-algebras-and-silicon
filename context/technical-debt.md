# Technical Debt

## Host resource snapshot is not yet published

**Status:** Open

`BeamFsm.HostResources` captures CPU count, total memory, and available memory at
startup. The snapshot currently remains inside the `HostResources` process; it
is not yet exposed through an explicit API or sent to ClusterManagement/Prolog.

**Next:** define ownership and the publication path, then send the startup
snapshot to the cluster-management flow. Periodic refresh is out of scope.

# Технический долг

## Снимок ресурсов хоста пока не передаётся дальше

**Статус:** Открыт

`BeamFsm.HostResources` получает число CPU, общую и доступную память при
старте. Пока снимок остаётся внутри процесса `HostResources`: явного API для
чтения и передачи данных в ClusterManagement/Prolog ещё нет.

**Дальше:** определить владельца данных и путь публикации, затем передать
стартовый снимок в тракт управления кластером. Периодическое обновление не
входит в текущий объём.
