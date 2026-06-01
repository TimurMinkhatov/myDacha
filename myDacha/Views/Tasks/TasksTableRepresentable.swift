import SwiftUI
import UIKit

struct TasksTableRepresentable: UIViewControllerRepresentable {
    var tasks: [DachaTask]
    var version: Int
    var onToggle: (DachaTask) -> Void
    var onDelete: (DachaTask) -> Void
    var onTap: (DachaTask) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UITableViewController {
        let vc = UITableViewController(style: .insetGrouped)
        vc.tableView.dataSource = context.coordinator
        vc.tableView.delegate = context.coordinator
        vc.tableView.register(UITableViewCell.self, forCellReuseIdentifier: "TaskCell")
        vc.tableView.backgroundColor = .systemGroupedBackground
        return vc
    }

    func updateUIViewController(_ uiViewController: UITableViewController, context: Context) {
        context.coordinator.parent = self
        context.coordinator.tableView = uiViewController.tableView
        uiViewController.tableView.reloadData()
    }

    final class Coordinator: NSObject, UITableViewDataSource, UITableViewDelegate {
        var parent: TasksTableRepresentable
        weak var tableView: UITableView?

        init(_ parent: TasksTableRepresentable) {
            self.parent = parent
        }

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            parent.tasks.count
        }

        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell", for: indexPath)
            let task = parent.tasks[indexPath.row]

            var config = cell.defaultContentConfiguration()
            config.text = task.title
            config.secondaryText = task.taskDescription.isEmpty ? task.seasonEnum.rawValue : "\(task.seasonEnum.rawValue) • \(task.taskDescription)"
            config.image = UIImage(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
            config.imageProperties.tintColor = task.isCompleted ? .systemGreen : .systemGray
            cell.contentConfiguration = config
            cell.accessoryType = .disclosureIndicator
            cell.backgroundColor = .secondarySystemGroupedBackground

            return cell
        }

        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            tableView.deselectRow(at: indexPath, animated: true)
            let task = parent.tasks[indexPath.row]
            parent.onTap(task)
        }

        func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
            let task = parent.tasks[indexPath.row]
            let title = task.isCompleted ? "Не сделано" : "Готово"
            let action = UIContextualAction(style: .normal, title: title) { [weak tableView] _, _, completion in
                self.parent.onToggle(task)
                completion(true)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    tableView?.reloadRows(at: [indexPath], with: .automatic)
                }
            }
            action.backgroundColor = .systemGreen
            action.image = UIImage(systemName: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
            return UISwipeActionsConfiguration(actions: [action])
        }

        func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
            let task = parent.tasks[indexPath.row]
            let action = UIContextualAction(style: .destructive, title: "Удалить") { _, _, completion in
                self.parent.onDelete(task)
                completion(true)
            }
            action.image = UIImage(systemName: "trash")
            return UISwipeActionsConfiguration(actions: [action])
        }

        func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
            parent.tasks.isEmpty ? nil : "Задачи на выбранный период"
        }
    }
}
